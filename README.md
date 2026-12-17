# Workflow demo

A minimal example of a research workflow with GitHub issues and AI agents:
every task is an issue, the work happens on a branch, the script posts its
results to the issue, the code is reviewed by a different AI model, and a pull
request brings the finished task into `main`.

The task here is deliberately small: a regression on R's built-in `cars` data
([issue #1](../../issues/1)).

## The workflow

1. **Issue.** The task, its specification and deliverable, and an executor and reviewer.
2. **Branch.** The code is written on a branch named after the issue (`1-cars-regression`).
   Commits reference the issue.
3. **Run and post.** `master_script.R` runs everything; with `POST_TO_ISSUE=1` the
   script posts its table and interpretation to the issue.
4. **Review.** A different model from the one that wrote the code reviews the branch,
   following the review guidelines in `AGENTS.md`.
5. **Pull request.** Once the team signs off, a pull request merges the branch into
   `main` and closes the issue. On `main`, `master_script.R` reproduces every final table.

## Run it

Requires R with `data.table` and `fixest`, and the GitHub CLI (`gh auth login`) for posting.

1. Copy `.env.example` to `.env` and set `PROJECT_DATA_DIR` to any local folder.
   (In a real project this is the shared Dropbox folder with the data.)
2. From the repo root:
   ```bash
   Rscript master_script.R                    # run everything
   POST_TO_ISSUE=1 Rscript master_script.R    # run and post results to the issue
   ```

## What is in here

| Path | What it is |
|---|---|
| `config.R` | Resolves each collaborator's data path from `.env`; no hardcoded paths |
| `master_script.R` | Runs every script in order: the replication package |
| `R/tex_output.R` | `etable_tex()`: regression tables to `output/tables/*.tex` |
| `R/github_output.R` | `post_etable_github()`: regression tables to a GitHub issue |
| `R/utils.R` | Small helpers (observation-count log, folder checks) |
| `AGENTS.md` | Rules for AI agents, including the review guidelines |
| `.github/` | Analysis issue template and pull request checklist |
