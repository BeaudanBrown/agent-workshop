---
name: synthetic-data
description: Build invented input data so an agent can run, debug and inspect an R `targets` pipeline whose real study data it must not see, and test its models by recovering planted effects. Use when a project's data is confidential or unavailable and you need to run its code, or when adding or checking the synthetic setup of such a project.
---

The goal is a **synthetic run**: the project's own pipeline, end to end, on invented inputs, in a store and output folder you may open freely. Structure comes from the source code and the user, never from the data. A project that already has `synthetic/` needs only the matching step below: a new input column (step 2 and step 5), a new model (step 7) or a check (step 6).

The template files are in `templates/` beside this file. `core.R`, `check-structure.R` and `generate.R` are generic: copy them byte-identical. `project.R`, `effects.R` and the two tests are starting points you fill in.

1. **Inventory from source.** Read the pipeline's input and preparation code only, never data files, caches or outputs. List every input file and every column the code reads, with what the code demands of it: type, labels it compares against, transforms (logged so must be > 0), parsing (`sub("_.*", ...)`), joins and their keys, filters, counts of distinct values. Done when every column reference in the preparation code is on the list.
2. **Draft the dictionary.** Write `synthetic/dictionary.csv` and `synthetic/blocks.csv` in the format in [`DICTIONARY.md`](DICTIONARY.md). Fill what the code tells you, mark `source` as `code`, and write `ASK` in every cell the code cannot answer.
3. **Ask once.** Collect every `ASK` into one batch of questions about structure only: row count, raw level labels and rough shares, ID and key shapes, which blocks go missing together and how often, missing-value encoding, file quirks. Offer to choose plausible literature ranges for numeric columns and let the user correct them. Use `agent-page` if the harness can show it, otherwise numbered questions in chat. Tell the user to omit values and IDs. Done when no `ASK` remains; `literature` guesses are fine.
4. **Generate.** Copy `core.R`, `check-structure.R` and `generate.R` into `synthetic/`. Write `project.R` from the template: `real_input_paths()` mirrors how the pipeline resolves real paths from `.env`; `generate_synthetic_inputs()` builds every input file, including files derived from the main table (linked files sharing IDs, invented exclusion lists). Copy `effects.R` with an empty list. Write `synthetic/README.md` naming the files and commands. Done when `Rscript --vanilla synthetic/generate.R` writes every input the pipeline reads.
5. **Isolate.** Wire the synthetic project into `_targets.yaml`, `_targets.R`, `.gitignore` and a run command, and propose the `AGENTS.md` carve-out, all as in [`ISOLATION.md`](ISOLATION.md). Record the carve-out only once the user confirms it. Done when `TAR_PROJECT=synthetic` builds the whole pipeline without errors and `_targets/` is untouched. A full run can take many minutes: start it as a tracked background job.
6. **Check structure.** Copy `test-synthetic-structure.R` into `tests/` and fill in its TODOs with real column names and the dictionary's constraints. Ask the user to run `Rscript --vanilla synthetic/check-structure.R` on the real files and paste the output after reading it. Fix the dictionary for every mismatch it reports, regenerate and rerun the synthetic pipeline.
7. **Recover planted effects.** For each model family the project fits, copy `test-effect-recovery.R`, plant one effect of known sign on the modelled scale, and run the generated data through the project's **real** preparation, fitting and inference functions. Assert the sign and that the interval excludes zero. Then set the planted coefficient to zero and confirm the test fails. Done when every model family has a recovery test that is _red_ without its effect and passes with it.
8. **Commit.** Confirm with `git ls-files synthetic tests` that every specification, script and test is tracked: project-wide ignore rules such as `*.csv` silently drop the dictionary. Generated data, the synthetic store and outputs stay untracked.

## Iterating on a synthetic run

- Change a figure's look by building one plot outside `targets`: `tar_read()` one branch of the plot job from the synthetic store, call the plot function on it, and view that PNG. Rebuild every plot once, at the end.
- Before adding a dimension to plots (a moderator, a variant, an inference type), count the views it multiplies into and agree that number with the user.
- `targets` keeps files it no longer tracks. After shrinking an output set, delete files absent from the file target before judging output size.
- Finish code changes with one full synthetic run and a look at its outputs.

## Pitfalls

- `fwrite` writes `NA` in a character column as an empty cell, which reads back as `""`, not missing. `write_table()` in `core.R` writes `NA` explicitly; use it for every generated file.
- A check that compares a column's distinct labels can print data when the column is numeric or free text. `check-structure.R` reports only the type mismatch, and only a count above ten labels; keep it that way when extending it.
- The structure check's no-argument mode reads `.env` and real files: the user runs it, never you.
