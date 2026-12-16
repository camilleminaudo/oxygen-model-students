# ============================================================================
# 1_lake_model.R -- dissolved oxygen (DO) in the surface layer of a lake
# ============================================================================
# This model already works. Click "Source" (top right of this window) to run it.
# It knows only one process: gas exchange with the air. You will add the others.
# Every flux is in mg/L PER DAY. The time step dt appears only once, in step 4.

if (!file.exists("helpers.R"))
  stop("Wrong folder. Menu: Session > Set Working Directory > To Source File Location")
lake <- read.csv("lake_data.csv")   # Lake Mendota (USA), 18 April to 21 November 2009
source("helpers.R")                 # show_run() and rmse()

# ---- 1. PARAMETERS ---------------------------------------------------------
kDO  <- 1      # gas exchange velocity (m/day)
zMix <- 10     # depth of the mixed surface layer (m)

# ---- 2. TIME, and the lake conditions at each time step ---------------------
dt    <- 1/48                       # time step (days): 1/48 = 30 minutes
time  <- seq(0, 217, by = dt)       # day 0 = 18 April, midnight
n     <- length(time)
temp  <- approx(lake$day, lake$temp,  xout = time)$y   # water temperature (degC)
light <- approx(lake$day, lake$light, xout = time)$y   # light (umol/m2/s)
wind  <- approx(lake$day, lake$wind,  xout = time)$y   # wind speed (m/s)

# ---- 3. STARTING POINT -----------------------------------------------------
DO    <- numeric(n)                 # an empty box for each time step
DO[1] <- 13.9                       # oxygen on day 0 (mg/L)

# ---- 4. THE MODEL: from now (i) to the next time step (i + 1) ---------------
for (i in 1:(n - 1)) {

  # Processes
  DOsat <- 9                                # oxygen at saturation (mg/L)
  Fatm  <- kDO * (DOsat - DO[i]) / zMix     # gas exchange (mg/L/day)

  # Balance: what comes in, minus what goes out
  dDOdt <- Fatm

  # Step forward in time
  DO[i + 1] <- DO[i] + dDOdt * dt
}

# ---- 5. RESULTS ------------------------------------------------------------
show_run("Level 0: gas exchange only", time, DO)   # <- change the label at each level
