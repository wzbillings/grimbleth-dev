source("~/.Rprofile")

# Enable fast downloading with pak
# Turn this off if you need to renv::restore() or it breaks for whatever reason
options(renv.config.pak.enabled = TRUE)

# Try to disable PPM
options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setenv(RSTUDIO_PKG_MANAGER_ENABLED = "0")

source("renv/activate.R")
