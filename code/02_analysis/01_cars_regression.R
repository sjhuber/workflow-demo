###############################################################################
## 01_cars_regression.R -- stopping distance and speed (issue #1)
##
## Regresses stopping distance on speed in R's built-in `cars` data
## (50 cars, 1920s; speed in mph, dist in feet):
##   (1) dist ~ speed
##   (2) dist ~ speed + speed^2
## Heteroskedasticity-robust standard errors.
##
## READS   datasets::cars (ships with R, no DATA_DIR input needed)
## WRITES  output/tables/cars_regression.tex
## POSTS   the table and a short interpretation to issue #1, only when run with
##         POST_TO_ISSUE=1, so the end-to-end master_script.R run never posts.
## RUN     Rscript code/02_analysis/01_cars_regression.R
##         POST_TO_ISSUE=1 Rscript code/02_analysis/01_cars_regression.R
###############################################################################

suppressPackageStartupMessages({
  library(data.table)
  library(fixest)
})

## ---- CONFIG: find the repo root and source config.R --------------------------
## Copy verbatim. It must stay at top level: .script_dir() finds this file by
## scanning the call stack for the source() frame, which only exists while the
## file is being sourced. Inside a function it silently falls back to getwd().
.script_dir <- function() {
  for (i in rev(seq_len(sys.nframe()))) {
    ofile <- sys.frame(i)$ofile
    if (!is.null(ofile)) return(dirname(normalizePath(ofile, winslash = "/", mustWork = FALSE)))
  }
  hit <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(hit)) return(dirname(normalizePath(sub("^--file=", "", hit[[1]]), winslash = "/", mustWork = FALSE)))
  normalizePath(getwd(), winslash = "/", mustWork = FALSE)
}
## Identify OUR config.R by the variable it defines, so an unrelated project's
## config.R higher up the tree is never picked up by mistake.
.is_repo_root <- function(d) {
  f <- file.path(d, "config.R")
  file.exists(f) && any(grepl("PROJECT_DATA_DIR", readLines(f, warn = FALSE), fixed = TRUE))
}
.repo <- .script_dir()
while (!.is_repo_root(.repo) && .repo != dirname(.repo)) .repo <- dirname(.repo)
if (!.is_repo_root(.repo)) stop("this project's config.R not found above ", .script_dir(), call. = FALSE)
source(file.path(.repo, "config.R"))

source(file.path(REPO_DIR, "R", "utils.R"))
source(file.path(REPO_DIR, "R", "tex_output.R"))
source(file.path(REPO_DIR, "R", "github_output.R"))

ISSUE <- 1

## ---- data -------------------------------------------------------------------
dt <- as.data.table(datasets::cars)
log_n(dt, "cars data")

## ---- regressions ----------------------------------------------------------------
setFixest_vcov(no_FE = "hetero")
m_linear    <- feols(dist ~ speed, data = dt)
m_quadratic <- feols(dist ~ speed + I(speed^2), data = dt)
models <- list(m_linear, m_quadratic)

labels <- c(dist = "Stopping distance (ft)", speed = "Speed (mph)", "I(speed^2)" = "Speed squared")

## ---- final table for the paper ------------------------------------------------------
etable_tex(models, "cars_regression.tex", dict = labels)

## ---- post to the issue ------------------------------------------------------------
b <- coef(m_linear)[["speed"]]
interpretation <- c(
  sprintf("**Interpretation.** Each additional mph adds about %.1f feet of stopping distance (column 1), against a mean distance of %.0f feet. At the mean speed of %.0f mph, ten mph more means roughly %.0f%% more stopping distance.",
          b, mean(dt$dist), mean(dt$speed), 100 * 10 * b / mean(dt$dist)),
  "",
  sprintf("The squared term in column 2 is positive (%.3f) but imprecise in 50 observations, so the data cannot distinguish the linear from the quadratic relationship that physics predicts (braking distance rises with speed squared).",
          coef(m_quadratic)[["I(speed^2)"]]),
  "",
  "**Actionables.** (1) Keep column 1 as the main specification. (2) Plot distance against speed with both fits before drawing conclusions from the curvature.",
  "",
  "Final table: `output/tables/cars_regression.tex`."
)

if (Sys.getenv("POST_TO_ISSUE") == "1") {
  post_etable_github(list("Stopping distance on speed" = models),
                     "Regression results", issue = ISSUE, dict = labels, notes = interpretation)
} else {
  post_etable_github(list("Stopping distance on speed" = models),
                     "Regression results", issue = ISSUE, dict = labels, notes = interpretation,
                     dry_run = TRUE)
  message("Dry run: set POST_TO_ISSUE=1 to post this to issue #", ISSUE)
}
