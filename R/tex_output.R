# tex_output.R -- write fixest etables as .tex files for the paper. Sourced, never run.
#
#   etable_tex(list(m1, m2, m3), "main_results.tex")
#
# Writes a float-free tabular into TAB_DIR (output/tables/, tracked in git), so the
# paper's table environment, caption and notes stay in the Overleaf source.

library(fixest)

table_style <- style.tex(
  "aer",
  yesNo = c("Yes", "No"),
  fixef.title = "\\midrule",
  fixef.where = "var",
  stats.title = "\\midrule",
  tabular = "*"
)

etable_tex <- function(models, file, order = "x", keep = NULL, drop = NULL, dict = TRUE,
                       extralines = NULL, headers = list("auto"), depvar = TRUE,
                       fitstat = ~ n + r2, out_dir = TAB_DIR) {
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
  out_path <- file.path(out_dir, file)
  etable(
    models,
    order = order,
    digits = "r3", digits.stats = "r3",
    fitstat = fitstat,
    coef.just = ".",
    tex = TRUE, float = FALSE, replace = TRUE,
    style.tex = table_style,
    file = out_path,
    keep = keep,
    drop = drop,
    dict = dict,
    extralines = extralines,
    headers = headers,
    depvar = depvar
  )

  # fixest's tex_multicol() leaves a stray "NA " before \cmidrule when a header
  # group in a stacked `headers` row is blank. The column range is right; only
  # the literal "NA " is a rendering bug. Strip it.
  tex_lines <- readLines(out_path)
  writeLines(gsub("NA \\\\cmidrule", "\\\\cmidrule", tex_lines), out_path)
  invisible(out_path)
}
