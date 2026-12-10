# Changelog

All notable changes to the Cresko Lab computing handbook. Versions follow
MAJOR.MINOR.PATCH: PATCH for corrections, MINOR for new pages or sections,
MAJOR for a reorganisation that changes URLs.

## [0.1.1] - 2026-12-10

Corrections after a review of the first release.

- Fixed a broken link: the workshop has no "Chapter 10, reproducible
  workflows"; Reproducibility now points to the course book's Quarto
  chapter and the workshop's FAIR chapter. New `course` variable in
  `_variables.yml` for the graduate course site.
- Brought Talapas facts in line with the RACS knowledge base: the Globus
  collection is *University of Oregon - Talapas2* (the old
  `uoregon#talapas` name is gone), LSRS is Large-Scale Research Storage
  requested through the Service Desk, and the partition table adds
  `memorylong` and `interactivegpu` and describes `interactive` and
  `preempt` correctly.
- `anchors.txt` is now written by every `quarto render` (a post-render
  step) and published, so the analysis sites' link checker can verify
  their links here; before, it was never in `docs/`.
- `format_code_blocks.py` now checks `skills/` and `reference/` (it
  looked in folders this site does not have) and keeps a `#!` line and
  its `#SBATCH` header together.
- Removed leftover single-cell workshop wording from 32 core glossary
  definitions, and the home page and README no longer present the
  RNA-seq/ATAC-seq sites as the only analyses the handbook serves.
- `run_tool.sh` and `build_envs.sh` pages now say the copies here only
  run inside the analysis repository; stale page paths in
  `positron_setup.sh` and in tool docstrings fixed.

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
