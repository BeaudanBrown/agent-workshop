# Planted effects for synthetic runs. Each element is function(data) -> data,
# applied to complete generated values before missingness. Write each effect
# on the scale the pipeline models: if preparation logs a column, multiply the
# raw column by exp(effect). Keep the list empty to generate structure only;
# effect-recovery tests pass their own list to generate_synthetic_inputs().
synthetic_effects <- list()
