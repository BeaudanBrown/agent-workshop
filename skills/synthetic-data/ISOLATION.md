# Isolated synthetic runs for R `targets` projects

The synthetic run must use its own store, inputs and outputs, and must never
load `.env`. Adapt names to the project.

`_targets.yaml` (create or extend):

```yaml
synthetic:
  store: _targets_synthetic
```

`_targets.R`, where the entrypoint loads machine-specific paths:

```r
# TAR_PROJECT=synthetic runs on invented inputs from synthetic/generate.R,
# with its own store and outputs, and never loads .env.
if (Sys.getenv("TAR_PROJECT") == "synthetic") {
  input_dir <- "synthetic/data"
  config_dir <- "synthetic/data/config"
  output_root <- "synthetic/outputs"
} else {
  dotenv::load_dot_env()
  input_dir <- Sys.getenv("PROJECT_DATA_DIR")
  config_dir <- "config"
  output_root <- Sys.getenv("OUTPUT_DIR", unset = "outputs")
}
```

Route every input, configuration and output path through those variables.
Configuration files holding participant IDs (exclusion lists) get invented
copies written by `project.R`; ID-free configuration is copied as is.

`.gitignore`: ignore `_targets_synthetic/`, `/synthetic/data/` and
`/synthetic/outputs/`. If the project ignores `*.csv`, add
`!synthetic/dictionary.csv` and `!synthetic/blocks.csv`.

`justfile` recipe (or the project's equivalent):

```make
# Invented data only: regenerate synthetic inputs and run the full pipeline on them.
synthetic:
    nix develop -c Rscript --vanilla synthetic/generate.R
    TAR_PROJECT=synthetic nix develop -c Rscript --vanilla -e 'targets::tar_make()'
```

Read synthetic targets with `TAR_PROJECT=synthetic` set, or
`tar_read(name, store = "_targets_synthetic")`.

## `AGENTS.md` carve-out

Add after the project's confidentiality rules, with the user's confirmation:

```markdown
**Synthetic runs.** Files under `synthetic/`, the synthetic store
`_targets_synthetic/` and `synthetic/outputs/` contain invented data only.
Agents may generate, run (`just synthetic` or `TAR_PROJECT=synthetic`), read
targets from, and inspect all of them, including plots and reports.
<List ID-free configuration files agents may read.> `.env`, `_targets/`,
<ID-bearing configuration> and real inputs and outputs stay under the rules
above. See `synthetic/README.md`.
```
