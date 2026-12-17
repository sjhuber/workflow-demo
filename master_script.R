###############################################################################
## master_script.R -- runs the whole project front to back. This IS the
## replication package: on main it must run end-to-end and produce the final
## tables and figures in output/.
##
## Usage, from the repo root:
##   Rscript master_script.R                   # every stage switched on in RUN below
##   Rscript master_script.R cleaning          # only the named stage(s), still in pipeline order
##   Rscript master_script.R --dry-run         # list the steps and check the scripts exist; runs nothing
##
## Each step runs in its own R process (Rscript), not with source(), so one
## script's objects, options or working directory never leak into the next.
## A failed step stops the whole run and names the step.
###############################################################################

source("config.R")

## ---- requirements -----------------------------------------------------------
## R (version used: 4.5.1) with: data.table, fixest

## ---- inputs no script builds (must already be in DATA_DIR) -------------------
##   none: the demo uses R's built-in cars data

## ---- stages, in dependency order ---------------------------------------------
## Add each new script to its stage. Paths are relative to the repo root.
STAGES <- list(
  analysis = c(
    "code/02_analysis/01_cars_regression.R"
  )
)

## Switch stages off here for a partial run (command-line arguments override this).
RUN <- c(analysis = TRUE)

## ---- runner -----------------------------------------------------------------
args    <- commandArgs(trailingOnly = TRUE)
dry_run <- "--dry-run" %in% args
wanted  <- setdiff(args, "--dry-run")

unknown <- setdiff(wanted, names(STAGES))
if (length(unknown)) stop("Unknown stage(s): ", paste(unknown, collapse = ", "),
                          ". Stages: ", paste(names(STAGES), collapse = ", "), call. = FALSE)

selected <- if (length(wanted)) names(STAGES) %in% wanted else RUN[names(STAGES)]
stages   <- STAGES[selected]

rscript <- file.path(R.home("bin"), "Rscript")
t_start <- Sys.time()

for (stage in names(stages)) {
  cat(sprintf("\n==== stage: %s ====\n", stage))
  for (script in stages[[stage]]) {
    path <- file.path(REPO_DIR, script)
    if (!file.exists(path)) stop("Script not found: ", script, call. = FALSE)
    if (dry_run) {
      cat("  would run:", script, "\n")
      next
    }
    cat(sprintf("  -> %s\n", script))
    t0 <- Sys.time()
    status <- system2(rscript, shQuote(path))
    if (status != 0) stop(sprintf("Step failed (exit %s): %s", status, script), call. = FALSE)
    cat(sprintf("     done in %.1f min\n", as.numeric(difftime(Sys.time(), t0, units = "mins"))))
  }
}

cat(sprintf("\nFinished in %.1f min.%s\n",
            as.numeric(difftime(Sys.time(), t_start, units = "mins")),
            if (dry_run) " (dry run: nothing was executed)" else ""))
