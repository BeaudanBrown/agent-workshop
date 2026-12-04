# Pipeline conventions

## Layout

`pipeline/` holds only target lists, one file per stage, numbered in running order. `R/` holds only functions, grouped by the same stages. The two entry scripts (`run-synthetic.R`, `run-real.R`) set options and list the stages; they differ in the `run` name, `.env` and the input targets. Each analysis in a project is a section inside the stage files, ordered so that reading `pipeline/` top to bottom follows the data.

## Spec tables and branching

A spec table is a `data.table` with one row per unit of work; its columns are the keys.

```r
tar_target(model_spec, data.table(outcome = c("a", "b"), predictor = "x")),
tar_target(model, fit_model(analysis_data, model_spec),
  pattern = map(model_spec), iteration = "list"),
tar_target(model_result, extract_result(model), pattern = map(model))
```

- `iteration = "vector"` (default) for tables, which combine back into one table. `iteration = "list"` only for objects that cannot combine: fitted models, plots.
- **Keys.** The fitted object carries its spec row: `list(fit = fit, spec = spec)`. Every extract function returns `cbind(spec[, ..keys], values)`, so each table starts with the same key columns in the same order. Downstream code filters on keys (`results[cohort == "paired"]`) and never refers to a branch by index or name.
- **Grouping rows of a data.table:** add a `tar_group` column and set `iteration = "group"`:
  `d[, tar_group := .GRP, by = g][]`. `tar_group_by()` needs dplyr.
- **Batching.** Each branch has overhead, so units that run in milliseconds belong in fewer, larger branches.
- **Provenance.** Keys on every output make a failed branch traceable to its spec row.

### Static branching: two cases

`tar_map()` is allowed only as an outer layer over a short list written in code, with dynamic `map()` inside, when the branches need:

1. **different upstream targets**, or
2. **different target settings** (`format`, `deployment`, resources).

Reason: a dynamic target depends on every target its command mentions. A command that switches between datasets per row reruns all branches when either dataset changes; one `tar_map` per dataset reruns only its own. Never statically branch over spec rows.

```r
tar_map(
  values = data.table(cohort = c("a", "b")), names = cohort,
  tar_target(fit, fit_model(cohort_data, specs), pattern = map(specs))
)
```

## Configuration

- **Analysis decisions** (model specs, covariates, thresholds, percentiles) are inline data.tables in a `pipeline/` file. They are reviewed as code and rerun what they change.
- **Display lookups** collaborators edit (labels, outcome settings) are CSV files in `config/`, tracked with `format = "file"`.
- **Participant-level lists** (exclusions) live with the data, never in `config/`.

## Files

Output files come from `format = "file"` targets that return their paths, written under `outputs/<run>/`. Input files are tracked the same way. `tar_source()` loads R scripts only.
