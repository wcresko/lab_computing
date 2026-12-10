# Changelog

All notable changes to the Cresko Lab computing handbook. Versions follow
MAJOR.MINOR.PATCH: PATCH for corrections, MINOR for new pages or sections,
MAJOR for a reorganisation that changes URLs.

## [0.1.0] - 2026-12-10

First release. The computing pages of the lab's bulk and single-cell
analysis site (`scrnaseq_pipeline` v0.12.0) moved here and were
generalised beyond the pipelines; the analysis site became two sites
(single-cell, bulk) that link here.

- Skills: your first two weeks, the command line (new), moving files
  (new: ssh, scp, rsync, Globus, OnDemand, Dropbox), Talapas, SLURM
  (running and debugging in one page), environments and containers,
  Positron and Jupyter, Git and GitHub, run_tool.sh (new page).
- Learn: why a cluster (new), data management, GC3F and the lab's data
  rule, lab rules for computing, reproducibility (new), offboarding.
- Reference: cheat sheets, the computing glossary (163 terms from
  `config/glossary.tsv`), file formats, getting help, this changelog.
- Tools: `glossary_build.py`, `check_links.py`, `format_code_blocks.py`,
  `preflight.sh`, `anchors.py` (publishes `anchors.txt` so the analysis
  sites can check their links here), copies of `positron_setup.sh`,
  `run_tool.sh` and `build_envs.sh`.
