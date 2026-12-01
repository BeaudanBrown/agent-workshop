# Generate invented inputs for synthetic pipeline runs.
# Run from the repository root: Rscript --vanilla synthetic/generate.R
source("synthetic/project.R")
generate_synthetic_inputs()
cat("Synthetic inputs written to synthetic/data\n")
