# From agent-workshop skills/synthetic-data. Generic: edit project.R instead.
#
# Compare an input file's structure with synthetic/dictionary.csv.
# Prints only column names, types and level labels that differ: no values,
# counts or identifiers. A human runs this on the real files and may pass the
# output to an agent after reading it. Agents run it on synthetic files only.
#
# Usage, from the repository root:
#   Rscript --vanilla synthetic/check-structure.R
#     Human operator only: project.R reads .env and checks every real input.
#   Rscript --vanilla synthetic/check-structure.R ROLE path/to/file.csv
#     Checks one explicitly named file against the dictionary rows for ROLE;
#     never reads .env. Agents use only this form, on synthetic files.
library(data.table)

observed_type <- function(values) {
  if (is.numeric(values)) "numeric" else "categorical"
}

check_structure <- function(file_role, path, dictionary_file = "synthetic/dictionary.csv") {
  dictionary <- fread(dictionary_file, na.strings = "")[file == file_role]
  data <- fread(path)
  problems <- character()
  missing <- setdiff(dictionary$column, names(data))
  if (length(missing)) {
    problems <- c(problems, paste("Missing column:", missing))
  }
  for (i in seq_len(nrow(dictionary))) {
    spec <- dictionary[i]
    if (!spec$column %in% names(data)) next
    values <- data[[spec$column]]
    expected <- if (spec$type %in% c("numeric", "id")) "numeric" else "categorical"
    if (spec$type != "string" && observed_type(values) != expected) {
      problems <- c(problems, sprintf(
        "Type of %s: dictionary %s, file %s", spec$column, expected, observed_type(values)
      ))
      # Skip the level check: a numeric column's "levels" would be its values.
      next
    }
    if (spec$type == "categorical" && !is.na(spec$levels)) {
      declared <- strsplit(spec$levels, ";", fixed = TRUE)[[1]]
      undeclared <- setdiff(unique(na.omit(as.character(values))), declared)
      # Level labels are structural; empty strings indicate blank-cell missing.
      # Many undeclared labels suggest free text or values, so print a count.
      if (length(undeclared) > 10L) {
        problems <- c(problems, sprintf(
          "%s has more than 10 undeclared levels (not printed)", spec$column
        ))
      } else if (length(undeclared)) {
        problems <- c(problems, sprintf(
          "Undeclared levels of %s: %s", spec$column, paste(sQuote(undeclared, FALSE), collapse = ", ")
        ))
      }
    }
  }
  extra <- setdiff(names(data), dictionary$column)
  if (length(extra)) {
    problems <- c(problems, sprintf("%d undeclared columns (not used by the pipeline unless listed)", length(extra)))
  }
  problems
}

report_structure <- function(file_role, path) {
  problems <- check_structure(file_role, path)
  cat(file_role, "file:\n")
  if (length(problems)) {
    writeLines(paste(" ", problems))
  } else {
    cat("  Structure matches the dictionary.\n")
  }
}

if (sys.nframe() == 0L) {
  arguments <- commandArgs(trailingOnly = TRUE)
  if (length(arguments)) {
    report_structure(arguments[[1]], arguments[[2]])
  } else {
    # Project hook: real_input_paths() maps dictionary file roles to paths.
    source("synthetic/project.R")
    paths <- real_input_paths()
    for (role in names(paths)) {
      report_structure(role, paths[[role]])
    }
  }
}
