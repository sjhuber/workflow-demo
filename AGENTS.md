# Instructions for AI agents working in this repository

## Never

- Read, print, copy or edit `.env` or any credential file.
- Hardcode an absolute path. Build paths from `DATA_DIR`, `REPO_DIR` and `TAB_DIR` (from `config.R`).
- Edit a final table by hand. Change the code and rerun it.
- Push to `main` or merge a pull request. Work on the task branch; the team merges.

## Always

- Work on the task's branch, named `<issue number>-<short-name>` (e.g. `1-cars-regression`).
- Reference the issue in every commit message: `Regress stopping distance on speed (#1)`.
- Add every new script to the right stage in `master_script.R`.
- Write final tables with `etable_tex()` and post results to the issue with `post_etable_github()`.
- Write down every assumption in the script header and in the issue.

## Review guidelines

Code review is done by a different model from the one that wrote the code, on the task
branch before the pull request. Compare the branch with `main` (`git diff main...HEAD`).
Report findings; do not fix them. Lead with the ones that change results, and for each give
the file and line, what is wrong, and a concrete case where it changes a number.

Check:

1. **Specification**: outcome, regressors, standard errors and sample match the issue.
2. **Results**: the table and the interpretation match what the code produces; magnitudes
   are stated correctly.
3. **Reproducibility**: the script is in `master_script.R`; no absolute paths; no
   hand-edited outputs; `Rscript master_script.R` runs from a fresh clone.
4. **Repo rules**: commits reference the issue; no data, credentials or `.env` in the diff.

Say plainly if you found nothing serious.
