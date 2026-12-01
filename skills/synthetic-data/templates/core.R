# From agent-workshop skills/synthetic-data. Generic: edit project.R instead.
#
# Dictionary-driven synthetic data. Every value is invented from the
# dictionary's levels and ranges; nothing is derived from study data.
library(data.table)

split_list <- function(cell) {
  if (is.na(cell) || cell == "") {
    character()
  } else {
    strsplit(cell, ";", fixed = TRUE)[[1]]
  }
}

read_dictionary <- function(path) {
  dictionary <- fread(path, na.strings = "")
  dictionary[is.na(missing_pct), missing_pct := 0]
  dictionary[]
}

# The typical value is the centre; min/max are about +/- 3 SD and enforced by
# truncation, so every value stays inside the stated range.
draw_numeric <- function(n, distribution, min, typical, max) {
  values <- if (distribution == "lognormal") {
    exp(rnorm(n, log(typical), (log(max) - log(min)) / 6))
  } else {
    rnorm(n, typical, (max - min) / 6)
  }
  pmin(pmax(values, min), max)
}

draw_categorical <- function(n, levels, probs) {
  sample(levels, n, replace = TRUE, prob = probs)
}

# Effects are functions(data) -> data applied before missingness, so a planted
# effect is present in complete cases.
read_effects <- function(path) {
  environment <- new.env()
  sys.source(path, envir = environment)
  environment$synthetic_effects
}

# One row per participant for one dictionary `file`. Draw order follows the
# dictionary rows, so reordering rows changes the generated values.
make_table <- function(dictionary, blocks, file_role, n, effects = list()) {
  columns <- dictionary[file == file_role]
  id_column <- columns[type == "id", column]
  data <- data.table(seq_len(n))
  setnames(data, id_column)
  for (i in seq_len(nrow(columns))) {
    spec <- columns[i]
    if (spec$type == "numeric") {
      data[,
        (spec$column) := draw_numeric(
          n,
          spec$distribution,
          spec$min,
          spec$typical,
          spec$max
        )
      ]
    } else if (spec$type == "categorical") {
      data[,
        (spec$column) := draw_categorical(
          n,
          split_list(spec$levels),
          as.numeric(split_list(spec$probs))
        )
      ]
    }
  }
  for (effect in effects) {
    data <- effect(data)
  }
  for (i in seq_len(nrow(blocks))) {
    block_columns <- columns[block == blocks$block[[i]], column]
    missing <- runif(n) < blocks$missing_pct[[i]] / 100
    data[missing, (block_columns) := NA]
  }
  for (i in seq_len(nrow(columns))) {
    spec <- columns[i]
    if (spec$missing_pct > 0) {
      missing <- runif(n) < spec$missing_pct / 100
      data[missing, (spec$column) := NA]
    }
  }
  data[]
}

# fwrite writes NA in character columns as an empty string by default, which
# reads back as "" rather than missing. Always write NA explicitly.
write_table <- function(data, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  fwrite(data, path, na = "NA")
  path
}
