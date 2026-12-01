# Run from the repository root: Rscript --vanilla tests/test-synthetic-structure.R
# Invented data only: generates into a temporary directory and checks it
# against synthetic/dictionary.csv. Never reads .env or study data.
#
# Template from agent-workshop skills/synthetic-data. Fill in the TODOs:
# one check_structure() call per generated file, the project's constraints
# (from the dictionary notes), and real column names for the broken copy.
library(data.table)

local({
  source("synthetic/project.R", local = TRUE)
  source("synthetic/check-structure.R", local = TRUE)
  directory <- tempfile("synthetic-structure-")
  on.exit(unlink(directory, recursive = TRUE))
  generated <- generate_synthetic_inputs(output_dir = directory)

  # Every generated file matches the dictionary.
  stopifnot(
    length(check_structure("main", file.path(directory, "main.csv"))) == 0L
    # TODO: one line per file role, plus constraints from the dictionary
    # notes, e.g. all(generated$main$conc > 0, na.rm = TRUE)
  )

  # The same seed reproduces identical inputs.
  again <- generate_synthetic_inputs(output_dir = directory)
  stopifnot(identical(generated, again))

  # A deliberately broken copy reports each kind of mismatch and never prints
  # values. TODO: replace the column names with real dictionary columns:
  # a numeric column, a categorical column with a few levels, and another
  # categorical column.
  numeric_column <- "TODO_numeric"
  categorical_column <- "TODO_categorical"
  other_categorical <- "TODO_other_categorical"
  dropped_column <- "TODO_any_column"
  broken <- copy(generated$main)
  broken[, (dropped_column) := NULL]
  broken[, (numeric_column) := paste0("<", get(numeric_column))]
  broken[1L, (categorical_column) := "UNDECLARED"]
  broken[, (other_categorical) := paste0("text", seq_len(.N))]
  broken[, unused_extra := 1]
  path <- file.path(directory, "broken.csv")
  write_table(broken, path)
  problems <- check_structure("main", path)
  stopifnot(
    paste("Missing column:", dropped_column) %in% problems,
    sprintf("Type of %s: dictionary numeric, file categorical", numeric_column) %in% problems,
    sprintf("Undeclared levels of %s: 'UNDECLARED'", categorical_column) %in% problems,
    sprintf("%s has more than 10 undeclared levels (not printed)", other_categorical) %in% problems,
    "1 undeclared columns (not used by the pipeline unless listed)" %in% problems,
    length(problems) == 5L,
    !any(grepl("[0-9]{3}", problems))
  )
  cat("PASS: synthetic inputs match the dictionary, reproduce from the seed,",
    "and mismatches are reported without values.\n")
})
