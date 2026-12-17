# config.R -- the ONLY place paths are resolved. Every script sources this file.
#
# Gives you:
#   DATA_DIR  the project's data folder in Dropbox / the shared drive (read from .env).
#             Each collaborator has a different local path; .env holds theirs.
#   REPO_DIR  this repository (the folder holding config.R).
#   TAB_DIR   REPO_DIR/output/tables   -- final .tex tables, tracked in git
#   FIG_DIR   REPO_DIR/output/figures  -- final figures, tracked in git
#
# Data never goes into the repo. Only final tables and figures do.

.env_var <- "PROJECT_DATA_DIR"

# Drop one matching pair of surrounding quotes, so PROJECT_DATA_DIR="..." works.
.strip_quotes <- function(value) {
  if (grepl('^".*"$', value) || grepl("^'.*'$", value)) {
    substr(value, 2L, nchar(value) - 1L)
  } else {
    value
  }
}

# Locate THIS file, so .env is found relative to the repo, not the caller's working directory.
.config_dir <- function() {
  for (i in rev(seq_len(sys.nframe()))) {
    ofile <- sys.frame(i)$ofile
    if (!is.null(ofile)) {
      return(dirname(normalizePath(ofile, winslash = "/", mustWork = FALSE)))
    }
  }
  hit <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(hit)) {
    return(dirname(normalizePath(sub("^--file=", "", hit[[1]]), winslash = "/", mustWork = FALSE)))
  }
  normalizePath(getwd(), winslash = "/", mustWork = FALSE)
}

# .env sits beside config.R and is looked for there only. Walking upward could
# silently load another project's .env and point the pipeline at the wrong data.
.load_dotenv <- function(path = file.path(.config_dir(), ".env")) {
  if (!file.exists(path)) return(invisible(NULL))
  for (line in readLines(path, warn = FALSE)) {
    line <- trimws(line)
    if (line == "" || startsWith(line, "#") || !grepl("=", line, fixed = TRUE)) next
    key <- trimws(sub("=.*", "", line))
    value <- .strip_quotes(trimws(sub("^[^=]*=", "", line)))
    # A variable already set wins. After editing .env, restart R (or use Rscript).
    if (Sys.getenv(key) == "") do.call(Sys.setenv, setNames(list(value), key))
  }
}

.load_dotenv()

REPO_DIR <- .config_dir()

.raw <- Sys.getenv(.env_var)
if (.raw == "") {
  stop(sprintf(
    "%s is not set. Copy .env.example to .env and point it at your local copy of the project data folder.",
    .env_var
  ), call. = FALSE)
}

DATA_DIR <- path.expand(.raw)

if (!dir.exists(DATA_DIR)) {
  stop(sprintf(
    "%s points to a folder that doesn't exist: %s\nCheck that Dropbox has finished syncing and the path in .env is correct.",
    .env_var, DATA_DIR
  ), call. = FALSE)
}

TAB_DIR <- file.path(REPO_DIR, "output", "tables")
FIG_DIR <- file.path(REPO_DIR, "output", "figures")

# GitHub repository for posting outputs to issues ("owner/name").
# Taken from .env if set, otherwise from the git remote.
GITHUB_REPO <- Sys.getenv("GITHUB_REPO")
if (GITHUB_REPO == "") {
  .remote <- tryCatch(
    suppressWarnings(system2("git", c("-C", shQuote(REPO_DIR), "remote", "get-url", "origin"),
                             stdout = TRUE, stderr = FALSE)),
    error = function(e) character(0)
  )
  if (length(.remote)) {
    GITHUB_REPO <- sub("\\.git$", "", sub("^.*github\\.com[:/]", "", .remote[[1]]))
  }
}
