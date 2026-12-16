# ============================================================================
# 2_numerics_lab.R -- same equation, different recipes to solve it
# ============================================================================
# A small pond that only exchanges oxygen with the air. This equation is simple
# enough to have an EXACT solution, so here we can measure the numerical error.
# It is the same pond as in the "Be the computer" exercise.

k        <- 1      # gas exchange velocity (m/day)
zMix     <- 2      # depth of the pond (m)
DOsat    <- 10     # oxygen at saturation (mg/L)
DO_start <- 4      # oxygen at the start (mg/L)
t_end    <- 20     # length of the simulation (days)

if (!file.exists("helpers.R"))
  stop("Wrong folder. Menu: Session > Set Working Directory > To Source File Location")
source("helpers.R")

# The equation: dDO/dt = k * (DOsat - DO) / zMix
slope <- function(DO) k * (DOsat - DO) / zMix

# The exact solution, from calculus
exact <- function(t) DOsat + (DO_start - DOsat) * exp(-k / zMix * t)


# ---- TASK 1. Euler ----------------------------------------------------------
# Euler = use the slope at the START of the step for the whole step.

solve_euler <- function(dt) {
  time  <- seq(0, t_end, by = dt)
  n     <- length(time)
  DO    <- numeric(n)
  DO[1] <- DO_start
  for (i in 1:(n - 1)) {
    DO[i + 1] <- DO[i] + slope(DO[i]) * dt
  }
  data.frame(time, DO)
}

dt <- 1                          # <- try 1, then 2, 4 and 5
compare(solve_euler(dt))


# ---- TASK 2. Heun -----------------------------------------------------------
# Heun = use the AVERAGE of the slopes at the start and at the end of the step.
# For now this function is a copy of Euler. Transform it into Heun.

solve_heun <- function(dt) {
  time  <- seq(0, t_end, by = dt)
  n     <- length(time)
  DO    <- numeric(n)
  DO[1] <- DO_start
  for (i in 1:(n - 1)) {
    DO[i + 1] <- DO[i] + slope(DO[i]) * dt      # <- replace this line
  }
  data.frame(time, DO)
}

compare(solve_euler(dt), solve_heun(dt))


# ---- TASK 3. How fast does the error shrink? --------------------------------
# Each row divides the time step by two. By how much is the error divided?

print(error_table())
