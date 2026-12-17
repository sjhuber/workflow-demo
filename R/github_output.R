# github_output.R -- post results to the task's GitHub issue. Sourced, never run.
#
#   post_etable_github(list("Main" = list(m1, m2)), "Baseline regressions", issue = 12)
#   post_table_github(sample_log(), "Sample selection", issue = 12)
#   post_markdown_github(c("Short interpretation ..."), "Interpretation", issue = 12)
#
# Requires the GitHub CLI (`gh`), logged in. The repository defaults to GITHUB_REPO
# from config.R. Use dry_run = TRUE to print the comment instead of posting it.
#
# Figures: gh cannot upload images to a comment. Commit the figure to output/figures
# on the task branch and link it, or drag it into the issue by hand.

.gh_comment <- function(body, issue, repo, dry_run) {
  if (dry_run) {
    cat(body, sep = "\n")
    return(invisible(NULL))
  }
  if (!nzchar(Sys.which("gh"))) stop("GitHub CLI `gh` not found. Install it and run `gh auth login`.", call. = FALSE)
  if (is.null(repo) || !nzchar(repo)) stop("No GitHub repo: set GITHUB_REPO in .env or pass repo =.", call. = FALSE)
  body_file <- tempfile(fileext = ".md")
  on.exit(unlink(body_file))
  writeLines(body, body_file)
  status <- system2("gh", c("issue", "comment", issue, "--repo", repo, "--body-file", body_file))
  if (status != 0) stop("gh issue comment failed for ", repo, "#", issue, call. = FALSE)
  invisible(NULL)
}

# Footer so every posted output says which script and commit produced it.
.provenance <- function() {
  commit <- tryCatch(
    suppressWarnings(system2("git", c("-C", shQuote(REPO_DIR), "rev-parse", "--short", "HEAD"),
                             stdout = TRUE, stderr = FALSE)),
    error = function(e) character(0)
  )
  script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  paste0("<sub>Posted ", format(Sys.time(), "%Y-%m-%d %H:%M"),
         if (length(script)) paste0(" from `", basename(script[[1]]), "`") else "",
         if (length(commit)) paste0(" at commit ", commit[[1]]) else "",
         "</sub>")
}

# One or more console-style etables in a SINGLE comment, each under its own
# subheading, in fenced code blocks so column alignment survives markdown.
# `tables` is a named list, one entry per section, each a model or list of models.
# `notes` is optional text (a string or character vector of paragraphs).
post_etable_github <- function(tables, title, issue, repo = GITHUB_REPO, notes = NULL,
                               fitstat = ~ n + r2, dict = TRUE, keep = NULL, dry_run = FALSE) {
  body <- paste0("### ", title)
  if (!is.null(notes)) body <- c(body, "", notes)
  for (section in names(tables)) {
    tab <- fixest::etable(
      tables[[section]],
      order = "x",
      digits = "r3", digits.stats = "r3",
      fitstat = fitstat,
      coef.just = ".",
      dict = dict,
      keep = keep
    )
    body <- c(body, "", paste0("**", section, "**"), "```", capture.output(print(tab)), "```")
  }
  .gh_comment(c(body, "", .provenance()), issue, repo, dry_run)
}

# Any data.frame / data.table (descriptives, sample-selection log) as a markdown table.
post_table_github <- function(df, title, issue, repo = GITHUB_REPO, notes = NULL,
                              digits = 3, dry_run = FALSE) {
  body <- c(paste0("### ", title), if (!is.null(notes)) c("", notes), "", md_table(df, digits))
  .gh_comment(c(body, "", .provenance()), issue, repo, dry_run)
}

# Free text (interpretation, assumptions, actionables).
post_markdown_github <- function(text, title, issue, repo = GITHUB_REPO, dry_run = FALSE) {
  .gh_comment(c(paste0("### ", title), "", text, "", .provenance()), issue, repo, dry_run)
}

md_table <- function(df, digits = 3) {
  df <- as.data.frame(df)
  fmt <- vapply(df, function(col) {
    if (is.numeric(col)) {
      is_int <- all(is.na(col) | col == round(col))
      out <- if (is_int) format(col, big.mark = ",", scientific = FALSE, trim = TRUE)
             else formatC(col, format = "f", digits = digits, big.mark = ",")
      out[is.na(col)] <- ""
      out
    } else {
      out <- as.character(col)
      out[is.na(out)] <- ""
      gsub("|", "\\|", out, fixed = TRUE)
    }
  }, character(nrow(df)))
  if (is.null(dim(fmt))) fmt <- matrix(fmt, nrow = nrow(df))
  align <- ifelse(vapply(df, is.numeric, logical(1)), "---:", ":---")
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("| ", paste(align, collapse = " | "), " |"),
    apply(fmt, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}
