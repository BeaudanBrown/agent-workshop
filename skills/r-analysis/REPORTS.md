# Figures and documents

## Plots

- ggplot2 with `theme_lab()` from the workbench package; compose panels with patchwork.
- **Screen images** for reports: `save_webp(plot, path)` (150 dpi). Print-quality PNG or PDF only for figures chosen for a paper or for collaborators to place in documents.
- **Count the views** a plot dimension will render (moderators x cohorts x outcomes x variants) and agree the total with the user before adding it. View count drives report size more than anything else.
- Iterate on a figure's look from one stored branch: `tar_read()` its inputs, call the plot function, view the image. Run the full rebuild once at the end.

## Documents

- Quarto is the document tool: HTML for exploration, `format: typst` for short PDF briefs. LaTeX and Word output stay out; collaborators paste exported tables and figures into their own documents.
- One `tar_quarto()` target per document. A document calls `tar_read()` and arranges; models, tables and plots are targets upstream, in parallel branches.
- The repository root is the Quarto project (`_quarto.yml`, `execute-dir: project`), so `tar_read()` finds the store.
- Each run renders `report/<name>-<run>.<ext>`; the synthetic and real documents never overwrite each other.
- Start from the template's report: `embed-resources: true` gives one file to send; past about 50 MB switch to a report folder.
- Reports that show observation points reveal participant-level data whatever the format; the user shares them as data.
