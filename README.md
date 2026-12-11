# Cresko Lab computing handbook

The computing every Cresko Laboratory (University of Oregon) analysis rests
on: the command line, the Talapas2 cluster and SLURM, software environments
and containers, Positron, Git, moving files, data management from the
sequencing core to the archive, and reproducibility. It applies to every
project in the lab, whatever the data. The analysis pipelines have sites of
their own that link back here; today those are the single-cell and bulk
RNA-seq/ATAC-seq sites rendered from
[lab_rnaseq_atacseq](https://github.com/wcresko/lab_rnaseq_atacseq).

**Site:** https://wcresko.github.io/lab_computing/ (rendered and published
by GitHub Actions on every push to `main`; `.github/workflows/publish.yml`).

## Layout

| Folder | What |
|---|---|
| `skills/` | one page per skill: first two weeks, command line, moving files, Talapas, SLURM, environments, Positron and Jupyter, Git, run_tool.sh |
| `learn/` | why a cluster, data management, GC3F and the data rule, lab rules, reproducibility, offboarding |
| `reference/` | cheat sheets, the computing glossary (from `config/glossary.tsv`), file formats, getting help, changelog |
| `tools/` | for lab members: `run_tool.sh` (any command as a job), `new_project.sh` (a project folder laid out the lab way), `positron_setup.sh`; for the site: `glossary_build.py`, `check_links.py`, `format_code_blocks.py`, `preflight.sh`, `anchors.py`, `shared_files.py` |
| `config/` | `glossary.tsv` (term, tags, definition), `delivery_record_template.txt` |
| `images/` | the Git and SLURM diagrams from the lab workshop |

## Building the site

Edit the `.qmd` sources, preview, check, and push; GitHub renders and
publishes. Nobody commits rendered HTML.

```bash
python3 tools/glossary_build.py --site core --out reference/_glossary.md   # if config/glossary.tsv changed
python3 tools/format_code_blocks.py        # one blank line between commands in every bash block
quarto preview                             # or: quarto render, then open docs/index.html (docs/ is ignored by Git)
bash tools/preflight.sh                    # syntax, generated files, links in the last local render
git add -A && git commit -m "..." && git push   # on a branch, then a pull request
```

| Workflow | When | What |
|---|---|---|
| `checks.yml` | every push and pull request | preflight, a render, no warnings, every internal link resolves |
| `publish.yml` | every push to `main` | renders and publishes to GitHub Pages (Settings, Pages, Source must be *GitHub Actions*) |
| `links.yml` | Mondays, and on demand | every external link on the site still answers |

Every render writes `anchors.txt` (every page and anchor of this site) as
a post-render step; the analysis sites' link checker downloads it from the
live site to verify their links here.

## Shared with the analysis repository

`run_tool.sh`, `positron_setup.sh`, `delivery_record_template.txt` and the
core glossary terms are owned here and copied into
[lab_rnaseq_atacseq](https://github.com/wcresko/lab_rnaseq_atacseq);
`envs/build_envs.sh` and the environment recipes are owned there. With both
repositories checked out side by side:

```bash
python3 tools/shared_files.py --check ../lab_rnaseq_atacseq   # what differs (also preflight step 7)
python3 tools/shared_files.py --sync  ../lab_rnaseq_atacseq   # copy this repository's versions across
```

## Glossary links

`config/glossary.tsv` is the single source of the glossary. After adding a
page or a term, `python3 tools/glossary_links.py` links the first use of
each key term on each page to its glossary entry (the list of terms is at
the top of the script); preflight step 8 lists any it would add.

## The review each fall

Each page shows *Last reviewed*, from `date:` in its front matter, beside
*Last edited*, from Git. Once a year, when the course gets its new
repository:

1. Point `course` in `_variables.yml` at the new course site, and check
   the chapter links (`python3 tools/check_links.py docs` after a render).
2. Check the Talapas facts (partitions, quotas, module versions, VPN and
   login) against the [Talapas Knowledge Base](https://wiki.talapas.uoregon.edu/).
3. Read each page; fix what is out of date and set its `date:` to the day
   you reviewed it (Oregon date, `YYYY-MM-DD`). Preflight step 8 lists pages not reviewed for a year.
4. Bump the version and add a changelog entry.

## Versions and licence

`VERSION` and `_variables.yml` carry the version; `CHANGELOG.md` says what
changed. Scripts are MIT, text and images CC BY 4.0 (`LICENSE`).
