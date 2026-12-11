# Changelog

All notable changes to the Cresko Lab computing handbook. Versions follow
MAJOR.MINOR.PATCH: PATCH for corrections, MINOR for new pages or sections,
MAJOR for a reorganisation that changes URLs.

## [0.3.2] - 2026-12-10

- "Last reviewed" dates were a day ahead (stamped in UTC); every page and
  this changelog now use the Oregon date. Preflight works out "today" in
  Oregon time and flags a review date in the future.

## [0.3.1] - 2026-12-10

- Home page: the F~ST~ figure is about 20% smaller, and the "New to the
  lab?" box and the course note sit below it, across the full width.

## [0.3.0] - 2026-12-10

Easier to find your way around.

- Every page with sections opens with a compact "On this page" box, in
  columns on wide screens, so the page keeps its full width.
- Home page: a "New to the lab?" box right under the introduction points
  to the day-one checklist and Your first two weeks; the "Where to start"
  and "three menus" sections are folded into two lines.
- New page, Day-one checklist (Skills menu): accounts, VPN,
  GitHub, Teams, Dropbox, laptop software and the first login, printable.
- The first use of key terms on each page (PIRG, login node, scratch,
  provenance, lock file and others) links to the glossary, with the
  definition on hover. `tools/glossary_links.py` adds them; the glossary
  now has an anchor for every term (`#term-pirg`).
- Each page shows when it was last reviewed (`date:` in its front matter)
  as well as when it was last edited; preflight lists pages not reviewed
  for a year. The README describes the review each fall.

## [0.2.6] - 2026-12-10

- Lab rule 8 and the offboarding checklist no longer mention a lab GitHub
  organisation: project repositories sit under Bill's `wcresko` account.

## [0.2.5] - 2026-12-10

- Home page subtitle: "Computational Quiver: the command line, Talapas
  and SLURM, environments, Positron, Git, and keeping data in order". The
  figure sits a little lower so it clears the now one-line subtitle.

## [0.2.4] - 2026-12-10

- Home page: the F~ST~ figure sits higher, beside the "Modified" line on
  wide screens, so there is no white space under the introduction; the
  caption is just the citation, linked to the paper.

## [0.2.3] - 2026-12-10

- Home page: the F~ST~ figure is smaller, with a shorter caption, and the
  introduction starts at the top beside it instead of floating in white
  space.

## [0.2.2] - 2026-12-10

Corrections from a final audit, and a new home-page figure.

- Home page: the stickleback photo is replaced by the lab's circular
  genome-wide F~ST~ plot from Lescak et al. 2015 (PNAS), beside the
  introduction (stacked on phones); the footer links to the current lab
  website.
- Home page on phones: the long links in the bulk and single-cell cards
  wrap instead of running off the screen.
- Talapas Knowledge Base links now point at its current home,
  wiki.talapas.uoregon.edu, with the page paths it uses now (the old
  uoracs.github.io paths ending in `.html` or `how-to_articles/` no
  longer match the knowledge base's pages).
- Glossary: project storage is not backed up by RACS (it said it was);
  an SSH key skips the password only over the UO VPN.
- VPN wording on the Talapas, transfer and Positron pages matches RACS:
  use the VPN on and off campus, because SSH keys only work on it.
- `run_tool.sh` examples on the transfer and GC3F pages use the copy in
  `~/bin`, not `tools/run_tool.sh`.
- Project repositories live under Bill's `wcresko` GitHub account, not a
  lab organisation.

## [0.2.1] - 2026-12-10

Layout.

- Wider pages: no "On this page" column, and the content uses the
  window's width up to 1,400 px on every page.
- Home page: a stickleback photo (Cresko Laboratory); the bulk and
  single-cell cards are the same height, bulk on the left, with their
  links lined up; bulk listed first in the menu and the data table too.
- "Modified" dates are each page's last commit, in Oregon time; before,
  the publish workflow gave every page the deploy date in UTC.

## [0.2.0] - 2026-12-10

New pages and tools so the handbook serves every project in the lab,
and the course is the place to learn the fundamentals.

- New page **Starting a project of your own** and `tools/new_project.sh`:
  one command lays out a non-pipeline project the lab way (config, sample
  sheet, decision log, recipe, batch template, provenance script, Quarto
  report, `.gitignore`, first commit).
- New page **AI assistants and the lab's data**: UO's green/amber/red data
  classes for the lab's data, what never goes into an AI tool, how to check
  generated code, agents on Talapas, and how AI help is recorded. New lab
  rule 12.
- `tools/run_tool.sh` now works in any folder (lab defaults, `RUN_TOOL_*`
  variables, `--env` with any environment, `--dry-run`) and still reads a
  pipeline's `config/config.sh` inside a pipeline checkout. Install it in
  `~/bin`.
- `tools/shared_files.py` checks and syncs the files shared with
  lab_rnaseq_atacseq; this repository owns `run_tool.sh`,
  `positron_setup.sh`, the delivery record template and the core glossary
  terms. The copy of `build_envs.sh` is gone; the page links to its owner.
- Home page: a table of the lab's kinds of data and where each workflow
  lives, and the course. Course book links on every skill and learn page,
  in Getting help, the glossary and the menu.
- From the course book, adapted for the lab: tidy rules for sample sheets
  (File formats), SLURM defaults and job variables (SLURM), Miniforge and
  Python virtual environments (Environments), deleting finished OnDemand
  sessions (Positron and Jupyter), laptop backups and the 3-2-1 rule (Data
  management), workflow managers (Reproducibility), Windows and WSL (First
  two weeks, Command line).
- The lab uses Microsoft Teams, not Slack.
- The site is now rendered and published by GitHub Actions
  (`publish.yml`); `docs/` is no longer committed. A weekly workflow
  (`links.yml`) checks every external link.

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
