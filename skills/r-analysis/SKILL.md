---
name: r-analysis
description: R analysis in targets pipelines. Use for any R work in a project - writing or changing R code, data.table preparation, models, ggplot2 plots, Quarto reports, pipeline structure, or the project's Nix flake - and when starting a new analysis project.
---

Every R project is a `targets` pipeline in a Nix flake built from the r-workbench template. The project's `README.md` and files are the source of truth for its layout; this skill holds the conventions behind them. Read the project's `AGENTS.md` for its data rules before anything else.

New project:
`nix flake init -t 'git+ssh://git@git.bepis.lol:12595/beau/r-workbench.git#project'` (add `--refresh` right after a workbench push), then fill in the dictionary with the [`synthetic-data`](../synthetic-data/SKILL.md) skill.

## Working a task

1. **Orient.** Read `pipeline/` in file order, one file per stage. Done when you can name the target producing each output you will touch.
2. **Change the stage that owns it** (table below). Functions go in `R/`, targets in `pipeline/`.
3. **Run synthetic.** `just run` then `just test`. Done when both exit 0 and you have opened what the change affects: `tar_read()` the target, view the plot, open the report.
4. **Stay synthetic.** Real runs (`just run-real`) belong to the user.

## Stages

Each stage consumes the previous stage's contract and nothing earlier.

| Stage | Does | Contract |
|---|---|---|
| 0 inputs | Synthetic file targets or real paths from `.env` | Same target names in both runs |
| 1 load | Read raw files | `read_checked()` matches the dictionary |
| 2 prepare | Clean, recode, impute, derive, exclude | `check_prepared()` matches `prepared_schema` |
| 3 models | One fit per spec row | Fit carries its spec row |
| 4 results | Tables, predictions | Keys first, then values |
| 5 plots | One image per spec row | Files under `outputs/<run>/` |
| 6 report | Quarto documents | Read targets, compute nothing |

Cleaning, imputation and exclusions happen in stage 2, so every later stage assumes the schema. Downstream code carries no `if (is.na())` guards, `tryCatch`, fallback paths or repeated consistency checks: an unexpected input errors loudly and gets fixed upstream. Scientifically specified missing-data handling is stage 2 work.

## Rules

- **Tabular data is `data.table`.** Read with `fread`; convert tables arriving from other packages with `as.data.table()` where they enter project code. Tidyverse packages stay out of project code (ggplot2 and patchwork are the exceptions). Idioms: [DATA-TABLE.md](DATA-TABLE.md) - read before writing joins, loops over columns, or anything that mutates a table.
- **Dynamic branching over spec rows, keys on every output.** Static branching only as an outer layer in two named cases. [PIPELINE.md](PIPELINE.md) - read before adding or changing a branched target, a spec table, configuration, or the file layout.
- **Functions are pure.** A function never modifies its inputs; targets write no files except file targets that return their paths; randomness comes from the one `tar_option_set(seed =)`.
- **Model functions read like the methods section:** formula, fit, return. Sample selection and spline knots belong there only when they differ per model.
- **Analysis decisions need approval.** Covariates, exclusions, transformations, contrasts, correction families and plot limits change only when the user says so, including during refactors.
- **Figures and documents:** ggplot2 with `theme_lab()` and patchwork, WebP for reports, one Quarto target per document. [REPORTS.md](REPORTS.md) - read before touching a plot, a `.qmd`, or report output.
- **Environment is the flake.** Add an R package or tool in the project's `flake.nix` (`rPackages` or `packages`), never with `install.packages()`. Formatting is `air`, enforced by the pre-commit check.
- **Workbench stays untouched** during project work. Write missing functionality in the project and tell the user it is a candidate for the workbench once a second project needs it.
- **Tests are `testthat`** in `tests/testthat/`. Every model family has an effect-recovery test (see `synthetic-data`).
