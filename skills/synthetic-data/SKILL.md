---
name: synthetic-data
description: Build the invented input data that lets an agent run, debug and inspect an R targets pipeline whose study data it must not see, and test its models by recovering planted effects. Use when a project's data is confidential or unavailable, when adding an input column or model to a project built from the r-workbench template, or when checking real data against the synthetic dictionary.
---

Every [`r-analysis`](../r-analysis/SKILL.md) project runs a **synthetic run** by default: its own pipeline, end to end, on invented inputs, in a store and output folder anyone may open. Structure comes from the source code and the user, never from the data. The project already has the machinery from the workbench template: `workbench::make_synthetic_table()`, the load check `read_checked()`, `synthetic/project.R`, the `synthetic` and `real` entries in `_targets.yaml`, and the `AGENTS.md` carve-out. This skill fills in what is specific to the project.

A project that lacks that machinery (it predates the template) first moves to the template layout under `r-analysis`.

1. **Inventory from source.** Read the input and preparation code only, never data files, caches or outputs. List every input file and every column the code reads, with what the code demands: type, labels it compares against, transforms (logged so must be > 0), parsing, joins and their keys, filters, counts of distinct values. Done when every column reference in the preparation code is on the list.
2. **Draft `synthetic/dictionary.csv` and `blocks.csv`** in the format in [`DICTIONARY.md`](DICTIONARY.md). Mark what the code tells you as `source = code`; write `ASK` in every cell the code cannot answer.
3. **Ask once.** Collect every `ASK` into one batch of questions about structure only: row count, raw level labels and rough shares, ID and key shapes, which blocks go missing together and how often, missing-value encoding, file quirks. Offer plausible literature ranges for numeric columns and let the user correct them. Use `agent-page` when the harness can show it, otherwise numbered questions in chat. Ask for no values and no IDs. Done when no `ASK` remains; `literature` guesses are fine.
4. **Generate in stage 0.** Fill in `synthetic/project.R`: one generator per input file, built on `make_synthetic_table()`, plus files derived from other tables (linked files sharing IDs, invented exclusion lists with synthetic row-number IDs). The stage-0 file targets depend on the dictionary, so editing it regenerates the data and reruns everything downstream. Done when `just run` builds every output from the generated files.
5. **Contract the load stage.** Each input goes through `read_checked(path, role, dictionary)`. The real run re-checks the real file against the dictionary on every run and stops with names, types and level labels, never values. Done when a deliberately broken synthetic file (a dropped column, a retyped column, a new level) fails with exactly those messages and nothing else.
6. **Recover planted effects.** For each model family, copy the template's recovery test: plant one effect of known sign on the modelled scale, generate, run the project's real preparation, fitting and result functions, and assert sign, significance and size. Then set the planted coefficient to zero and confirm the test goes _red_. Done when every model family has a test that is red without its effect and green with it.
7. **Commit.** `git ls-files synthetic tests` must list the dictionary, blocks, project file and tests: project-wide ignore rules such as `*.csv` silently drop specification files. Generated data, the synthetic store and `outputs/synthetic/` stay untracked.

## When the real data disagrees

The user's real run reports drift as a load-stage error naming columns, types and labels. Fix the dictionary (or the code that assumed the old structure) from that message, then rerun synthetic. Because the dictionary is a pipeline input, the fix reruns exactly what depends on it.

## Pitfalls

- `fwrite` writes `NA` in a character column as an empty cell, which reads back as `""`. `write_table()` writes `NA` explicitly; use it for every generated file.
- Constraints the code imposes (logged so > 0, exactly two distinct values, a join key) go in the dictionary's `notes`, where the next agent finds them.
- Check messages that quote a column's distinct values can print data when the column is numeric or free text. The workbench check prints labels only for categorical columns and only a count above ten; keep it that way when extending it.
- Count the views a report will render before scaling a synthetic run up: multiplying dimensions produced 7,500 images and a 639 MB report once.
- `targets` does not delete files it stops tracking. After shrinking an output set, remove stale files before judging output size.
