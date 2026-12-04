# Dictionary format

`synthetic/dictionary.csv` has one row per input column the pipeline reads.
Every cell is structure or a plausible range: never a value copied from data.

| Column | Meaning |
|---|---|
| `file` | Role of the input file, e.g. `main`, `batch`. The role name passed to `read_checked()` and `make_synthetic_table()`. |
| `column` | Exact column name in the raw file, before any transformation. |
| `type` | `id` (row number, the join key), `numeric`, `categorical` or `string` (generated in `project.R`). |
| `levels`, `probs` | Semicolon lists for `categorical`: raw labels exactly as stored, and their proportions. |
| `distribution` | `normal` or `lognormal` for `numeric`. Use `lognormal` for skewed positive measures (concentrations, volumes, counts per hour). |
| `min`, `typical`, `max` | Range for `numeric`. The generator treats min/max as about ±3 SD around `typical` and truncates to them. |
| `block` | Missingness block: columns measured together go missing together. |
| `missing_pct` | Extra per-variable missingness, in percent, on top of the block's. |
| `source` | `code` (read from source), `user` (the user said so) or `literature` (your plausible guess, open to correction). |
| `notes` | Every constraint the code imposes: logged so must be > 0; parsed as `prefix_number`; exactly two distinct values; inner-join key. |

Draw order follows the dictionary rows, so reordering rows changes every
generated value. `synthetic/blocks.csv` has `block,missing_pct,notes`: one row
per block, the share of rows where the whole block is missing.

Each `id` column becomes `seq_len(n)`, so a single `id` per file role.
Columns that depend on other files (a batch file keyed by participant, an
exclusion list of IDs) are built in `project.R`, not in the dictionary.
