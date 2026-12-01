# Project hooks for the synthetic-data template (agent-workshop
# skills/synthetic-data). Everything specific to this project lives here;
# core.R and check-structure.R stay byte-identical to the template.
source("synthetic/core.R")

# Real input paths, resolved exactly as the pipeline resolves them. Called
# only by check-structure.R's no-argument mode, which a human runs. Names are
# the dictionary's `file` roles.
real_input_paths <- function(env_file = ".env") {
  dotenv::load_dot_env(env_file)
  c(
    main = file.path(Sys.getenv("PROJECT_DATA_DIR"), "main.csv")
  )
}

# Returns invented inputs and writes them where the synthetic pipeline run
# reads them. Add derived files here (lookup tables, linked files sharing IDs,
# invented exclusion lists) rather than in core.R.
generate_synthetic_inputs <- function(
  output_dir = "synthetic/data",
  dictionary_file = "synthetic/dictionary.csv",
  blocks_file = "synthetic/blocks.csv",
  effects = read_effects("synthetic/effects.R"),
  n = 300L,
  seed = 1L
) {
  set.seed(seed)
  dictionary <- read_dictionary(dictionary_file)
  blocks <- fread(blocks_file)
  main_data <- make_table(dictionary, blocks, "main", n, effects)
  write_table(main_data, file.path(output_dir, "main.csv"))
  invisible(list(main = main_data))
}
