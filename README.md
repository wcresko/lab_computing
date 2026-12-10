# Cresko Lab computing handbook

The computing every Cresko Laboratory (University of Oregon) analysis rests
on: the command line, the Talapas2 cluster and SLURM, software environments
and containers, Positron, Git, moving files, data management from the
sequencing core to the archive, and reproducibility. It is the first of the
lab's three sites; the analyses themselves are on the single-cell and bulk
sites rendered from [lab_rnaseq_atacseq](https://github.com/wcresko/lab_rnaseq_atacseq),
which link back here.

**Site:** https://wcresko.github.io/lab_computing/ (rendered from `docs/`,
served by GitHub Pages).

## Layout

| Folder | What |
|---|---|
| `skills/` | one page per skill: first two weeks, command line, moving files, Talapas, SLURM, environments, Positron and Jupyter, Git, run_tool.sh |
| `learn/` | why a cluster, data management, GC3F and the data rule, lab rules, reproducibility, offboarding |
| `reference/` | cheat sheets, the computing glossary (from `config/glossary.tsv`), file formats, getting help, changelog |
| `tools/` | `glossary_build.py`, `check_links.py`, `format_code_blocks.py`, `preflight.sh`, `anchors.py`; copies of `positron_setup.sh`, `run_tool.sh`, `build_envs.sh` for download |
| `config/` | `glossary.tsv` (term, tags, definition), `delivery_record_template.txt` |
| `images/` | the Git and SLURM diagrams from the lab workshop |

## Building the site

```bash
python3 tools/glossary_build.py --site core --out reference/_glossary.md   # if config/glossary.tsv changed
python3 tools/format_code_blocks.py        # one blank line between commands in every bash block
bash tools/preflight.sh                    # syntax, generated files, links in the last render
quarto render                              # builds docs/ and docs/anchors.txt
git add -A && git commit -m "render site" && git push
```

`docs/anchors.txt` lists every page and anchor of this site; the analysis
sites' link checker downloads it to verify their links here.

## Versions and licence

`VERSION` and `_variables.yml` carry the version; `CHANGELOG.md` says what
changed. Scripts are MIT, text and images CC BY 4.0 (`LICENSE`).
