# helpers.R -- plotting and scoring functions. You do not need to edit this file.
# Only base R is used: there is no package to install.

if (!exists(".runs")) .runs <- list()        # memory of your previous runs
reset_runs <- function() { .runs <<- list(); invisible() }

.month_at  <- c(13, 44, 74, 105, 136, 166, 197)   # day number of the 1st of each month
.month_lab <- c("May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov")

.check_run <- function(time, DO) {
  if (length(time) != length(DO))
    stop("`time` has ", length(time), " values but your model result has ", length(DO),
         ". Did you change dt without running the whole script again?", call. = FALSE)
  if (any(!is.finite(DO)))
    stop("Your model result contains missing or infinite values, first at step i = ",
         which(!is.finite(DO))[1],
         ".\n  Check the last line you added: a missing [i], or a parameter with no value?",
         call. = FALSE)
}

orange <- "#f47230"; blue <- "#257de0"

# Typical distance between model and observations (root mean square error, mg/L)
rmse <- function(time, DO, from = 0, to = 217) {
  .check_run(time, DO)
  ok <- lake$day >= max(from, min(time)) & lake$day <= min(to, max(time))
  model <- approx(time, DO, xout = lake$day[ok])$y
  sqrt(mean((model - lake$DO_obs[ok])^2, na.rm = TRUE))
}

# Plot this run (orange) over the observations (black) and your previous run (blue),
# then print the scoreboard. The axis follows this run: if the previous one was far
# too high, its blue line leaves the plot.
show_run <- function(label, time, DO, zoom = c(100, 110)) {
  .check_run(time, DO)
  before <- if (length(.runs)) .runs[[length(.runs)]] else NULL

  panel <- function(xlim, months) {
    in_x <- function(t) t >= xlim[1] & t <= xlim[2]
    ylim <- range(0, lake$DO_obs[in_x(lake$day)], DO[in_x(time)], na.rm = TRUE)
    ylim[2] <- ylim[2] * 1.15                       # room for the legend
    plot(lake$day, lake$DO_obs, type = "l", xlim = xlim, ylim = ylim, xaxt = "n",
         xlab = "", ylab = "Oxygen (mg/L)", las = 1)
    if (months) axis(1, .month_at, .month_lab) else axis(1)
    if (!is.null(before)) lines(before$time, before$DO, col = blue)
    lines(time, DO, col = orange, lwd = 1.5)
  }
  old <- par(no.readonly = TRUE); on.exit(par(old))
  tryCatch({
    par(mfrow = c(2, 1), mar = c(2.5, 4, 2, 1))
    panel(c(0, 217), TRUE)
    title(label, adj = 0, cex.main = 1)
    legend("topright", bty = "n", lty = 1, lwd = 2, cex = 0.8, horiz = TRUE,
           legend = c("observed", "this run", if (!is.null(before)) "previous run"),
           col = c("black", orange, if (!is.null(before)) blue))
    panel(zoom, FALSE)
    title(paste("Zoom: day", zoom[1], "to", zoom[2]), adj = 0, cex.main = 1)
  }, error = function(e) {
    if (grepl("margins", conditionMessage(e)))
      message("The Plots pane is too small: make it bigger and run again.")
    else stop(e)
  })

  .runs[[label]] <<- NULL                     # same label = replace the old result
  .runs[[label]] <<- list(time = time, DO = DO, rmse = rmse(time, DO))
  cat("\n--- Scoreboard: typical error in mg/L (smaller = closer to the data) ---\n")
  for (n in names(.runs))
    cat(sprintf("  %-34s %7.2f   (oxygen from %.1f to %.1f)\n", n, .runs[[n]]$rmse,
                min(.runs[[n]]$DO), max(.runs[[n]]$DO)))
}

# ---- Used only in 2_numerics_lab.R ----

# Plot one or two numerical solutions against the exact one
compare <- function(euler, heun = NULL) {
  t <- seq(0, t_end, length.out = 400)
  plot(t, exact(t), type = "l", lwd = 3, col = "grey65", las = 1,
       ylim = range(0, 15, euler$DO, heun$DO) * c(1, 1.3),
       xlab = "Time (days)", ylab = "Oxygen (mg/L)")
  lines(euler$time, euler$DO, type = "o", pch = 19, col = orange)
  if (!is.null(heun)) lines(heun$time, heun$DO, type = "o", pch = 17, col = blue)
  legend("topleft", bty = "n", lwd = 2, pch = c(NA, 19, if (!is.null(heun)) 17),
         legend = c("exact solution", "Euler", if (!is.null(heun)) "Heun"),
         col = c("grey65", orange, if (!is.null(heun)) blue))
}

# Largest error of each scheme for smaller and smaller time steps
error_table <- function(dts = c(2, 1, 0.5, 0.25, 0.125)) {
  worst <- function(run) max(abs(run$DO - exact(run$time)))
  data.frame(dt = dts,
             euler = signif(sapply(dts, function(d) worst(solve_euler(d))), 2),
             heun  = signif(sapply(dts, function(d) worst(solve_heun(d))), 2))
}
