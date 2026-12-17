# utils.R -- small helpers every script can use. Sourced, never run.

# Create a folder and stop if that failed. dir.create() returns FALSE both when
# creation fails and when the folder already exists, so check dir.exists() instead.
ensure_dir <- function(path) {
  dir.create(path, showWarnings = FALSE, recursive = TRUE)
  if (!dir.exists(path)) stop("Could not create folder: ", path, call. = FALSE)
  invisible(path)
}

# Fail early and by name on a missing input, rather than deep inside a join.
require_file <- function(path) {
  if (!file.exists(path)) stop("input not found: ", path, call. = FALSE)
  invisible(path)
}

# Observation-count log for sample-selection tables.
# Call after every filter or merge; sample_log() returns the waterfall so far.
.sample_log <- new.env()
.sample_log$rows <- list()

log_n <- function(dt, step, id = NULL) {
  n_ids <- if (is.null(id)) NA_integer_ else data.table::uniqueN(dt[[id]])
  row <- data.table::data.table(step = step, n_obs = nrow(dt), n_ids = n_ids)
  .sample_log$rows[[length(.sample_log$rows) + 1L]] <- row
  cat(sprintf("[%d] %-55s %10s obs%s\n", length(.sample_log$rows), step,
              format(nrow(dt), big.mark = ","),
              if (is.na(n_ids)) "" else sprintf("  %s unique %s", format(n_ids, big.mark = ","), id)))
  invisible(dt)
}

sample_log <- function() data.table::rbindlist(.sample_log$rows)

reset_sample_log <- function() {
  .sample_log$rows <- list()
  invisible(NULL)
}
