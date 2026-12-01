# Run from the repository root: Rscript --vanilla tests/test-effect-recovery.R
# Invented data only. Plants a known effect, generates inputs into a temporary
# directory, and runs the project's REAL preparation, fitting and inference
# functions on them. Never sources the pipeline entrypoint, .env or study data.
#
# Template from agent-workshop skills/synthetic-data. Replace each TODO with
# calls to the project's own functions: never re-implement the model here.
library(data.table)
# TODO: source the R files that define preparation, fitting and inference,
# naming each file explicitly.
source("synthetic/project.R")

# TODO: the effect, written on the modelled scale. Make it large enough that
# the synthetic sample size detects it reliably.
planted <- list(function(data) {
  data[, TODO_outcome := TODO_outcome + 0.8 * as.numeric(scale(TODO_exposure))]
})

directory <- tempfile("synthetic-recovery-")
on.exit(unlink(directory, recursive = TRUE))
generate_synthetic_inputs(output_dir = directory, effects = planted)

# TODO: read the generated files and run them through the project's real
# preparation, then fit and extract the estimate the planted effect targets.
prepared <- TODO_prepare(fread(file.path(directory, "main.csv")))
estimate <- TODO_fit_and_extract(prepared)

# Recovered: right sign, interval excludes zero (and, if the estimand is on
# the planted scale, roughly the planted size).
stopifnot(
  estimate$estimate > 0,
  estimate$conf_low > 0
)
cat("PASS: planted effect recovered by the project's own pipeline functions\n")

# Before committing, set the planted coefficient to 0 and confirm this test
# FAILS. A recovery test that passes without the effect checks nothing.
