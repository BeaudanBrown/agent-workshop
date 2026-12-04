# data.table idioms

## Joins

- New table: `merge(x, y, by = "id", all.x = TRUE, sort = FALSE)`. The join type is written out.
- Add columns to a table you own: `x[y, on = "id", col := i.col]`.
- `merge()` wraps the bracket join, so speed is identical; choose for readability.
- A join on a key that must be unique is guarded once, in stage 2 where the key is prepared, not at each join.

## Column names held in variables

```r
d[, .(m = mean(x)), env = list(x = column)]   # a column inside an expression
d[, ..columns]                                 # select columns by a character vector
d[, lapply(.SD, mean), .SDcols = columns]      # apply across columns
d[, (new_name) := value]                       # assign to a named column
```

`get()` and `eval(parse())` stay out.

## Building tables

- Per-group work: `d[, f(.SD), by = group]`.
- Per-row-of-a-spec work inside a function: `rbindlist(lapply(seq_len(nrow(spec)), function(i) ...))`.
- Prefix keys onto results with `cbind(spec[, ..keys], result)`.
- `for` loops are for side effects. Never grow a list or table inside a loop.

## Mutation

- A function that receives a table and adds columns starts with `copy()`.
- Tables combined from dynamic branches (and read back by `tar_read()`) carry a broken self-reference; `:=` on them warns or copies silently. `copy()` them first.
- Chain with `dt[...][...]` or name intermediates; no pipes.
- A column derived once in stage 2 is not re-derived downstream.

## Packages that return other types

`marginaleffects`, `readxl` and friends return tibbles or data.frames: wrap with `as.data.table()` at the call site and move on.
