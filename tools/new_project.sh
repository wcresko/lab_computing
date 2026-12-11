#!/bin/bash
# =============================================================================
# tools/new_project.sh - start a lab project that is not run by a lab pipeline.
#
# In plain words:
#   Makes one project folder laid out the lab way (learn/data_management.qmd#layout):
#   a config file, a sample sheet, a decision log, an environment recipe, a
#   batch-script template that reads the config, a provenance script, a Quarto
#   report and a .gitignore that keeps data out of Git; then `git init` and a
#   first commit. Everything it writes is plain text you are meant to edit.
#   It is one self-contained file: download it, or run it from a clone of
#   lab_computing. The analysis pipelines have their own new_project.sh.
#
# Usage, on Talapas (or a laptop):
#   bash new_project.sh <species>_<tissue>_<year>_<initials>              # in /projects/nereus/$USER
#   bash new_project.sh stickleback_gill_2027_abc --root /some/other/dir
#   bash new_project.sh stickleback_gill_2027_abc --raw /projects/nereus/$USER/raw/GC3F_1234
#        (--raw links a delivery folder in as raw/; repeat it for more than one)
#   bash new_project.sh ... --no-git                                    # skip git init
# =============================================================================
set -euo pipefail
usage() { sed -n 2,21p "$0"; exit 1; }
name="${1:-}"; [ -n "${name}" ] || usage; shift
case "${name}" in -*) usage ;; esac
root="/projects/${PIRG:-nereus}/${USER:-$(whoami)}"; raws=(); git=1
while [ $# -gt 0 ]; do case "$1" in
  --root) root="$2"; shift 2 ;; --raw) raws+=("$2"); shift 2 ;; --no-git) git=0; shift ;;
  *) usage ;; esac; done
if ! [[ "${name}" =~ ^[a-z0-9]+(_[a-z0-9]+)+$ ]]; then
  echo "project names are lower case with underscores, e.g. stickleback_gill_2027_abc" >&2; exit 1; fi
dir="${root}/${name}"
[ -e "${dir}" ] && { echo "${dir} already exists; nothing written" >&2; exit 1; }

mkdir -p "${dir}"/{config,scripts,raw,analysis/{data,output,provenance},logs}
cd "${dir}"
for r in "${raws[@]+"${raws[@]}"}"; do ln -s "${r}" "raw/$(basename "${r}")"; done
year=$(date +%Y); today=$(date +%Y-%m-%d)

cat > config/config.sh <<EOF
# config/config.sh - every setting of ${name}, in one place.
# Scripts read it with:  source config/config.sh   (from the project root)
# A changed setting is a rerun of the steps it affects, never an edited script.
export PROJECT=${name}
export PIRG=${PIRG:-nereus}                          # sbatch --account
export PROJECT_DIR=${dir}
export RAW=\${PROJECT_DIR}/raw                        # raw data, linked, never edited
export OUT=\${PROJECT_DIR}/analysis/output            # tables and figures (keep)
export DATA=\${PROJECT_DIR}/analysis/data             # intermediate objects (regenerable)
export PROV=\${PROJECT_DIR}/analysis/provenance       # config, versions, lock files (keep)
export LOGS=\${PROJECT_DIR}/logs
export SCRATCH=/scratch/\${PIRG}/\${USER}/\${PROJECT}  # large temporary files (purged after 90 days)
export SAMPLES=\${PROJECT_DIR}/config/samples.tsv
export SEED=${year}                                  # one seed, passed to every tool that samples
export CONDA_MODULE=miniconda3/20260319
export ENV_NAME=${name%%_*}-${year}                  # built from environment.yml
export SLURM_PARTITION=compute
EOF

printf 'sample_id\tcondition\treplicate\tfile_r1\tfile_r2\tnotes\n' > config/samples.tsv

cat > config/decisions.md <<EOF
# Decision log: ${name}

One dated entry per choice that changes a result: a threshold and the plot
that justified it, a sample dropped and why, a parameter changed after review.
Newest at the bottom. See learn/reproducibility.qmd#decisions in the lab handbook.

## ${today}

- Project started with tools/new_project.sh.
EOF

cat > environment.yml <<EOF
# environment.yml - the software for ${name}. Build it with:
#   module load miniconda3/20260319
#   conda env create --solver=libmamba -f environment.yml
# Change this file and run  conda env update -f environment.yml --prune ; never install by hand.
# After a good build:  conda list --explicit > environment.lock.txt  and commit both.
name: ${name%%_*}-${year}
channels:
  - conda-forge
  - bioconda
dependencies:
  - r-base=4.4
  - r-tidyverse
  - python=3.12
  - pandas
  - samtools
EOF

cat > scripts/00_template.sbatch <<'EOF'
#!/bin/bash
#SBATCH --account=nereus
#SBATCH --partition=compute
#SBATCH --job-name=step00
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err
# Submit from the project root:  sbatch scripts/00_template.sbatch
# Copy this file for each step (01_align.sbatch, 02_count.sbatch, ...).
set -euo pipefail
source config/config.sh
module purge
module load "${CONDA_MODULE}"
eval "$(conda shell.bash hook)"
conda activate "${ENV_NAME}"
export R_LIBS_USER=""

out="${DATA}/00_example.done"
if [ -e "${out}" ]; then echo "skip: ${out} exists"; exit 0; fi   # a checkpoint: rerun by deleting it

echo "step 00 on $(hostname) with ${SLURM_CPUS_PER_TASK} cpus"
# ... the work, reading ${SAMPLES} and writing under ${DATA} or ${OUT} ...
touch "${out}"
EOF

cat > scripts/provenance.sh <<'EOF'
#!/bin/bash
# scripts/provenance.sh - record what was run, with which software and settings.
# Run it at the end of every analysis run (or as the last job of a chain):
#   bash scripts/provenance.sh
set -euo pipefail
source config/config.sh
stamp=$(date +%Y%m%d_%H%M%S); p="${PROV}/${stamp}"; mkdir -p "${p}"
cp config/config.sh config/samples.tsv config/decisions.md environment.yml "${p}/"
git log -1 --format='%H %ad %s' --date=iso > "${p}/commit.txt" 2>/dev/null || echo "not a git repository" > "${p}/commit.txt"
git status --short > "${p}/git_status.txt" 2>/dev/null || true
if command -v conda >/dev/null 2>&1; then conda list --explicit > "${p}/environment.lock.txt" 2>/dev/null || true; fi
if command -v Rscript >/dev/null 2>&1; then Rscript -e 'writeLines(capture.output(sessionInfo()), commandArgs(TRUE)[1])' "${p}/sessionInfo.txt" || true; fi
if command -v python >/dev/null 2>&1; then python -m pip freeze > "${p}/pip_freeze.txt" 2>/dev/null || true; fi
echo "provenance written to ${p}"
EOF

cat > report.qmd <<EOF
---
title: "${name}"
date: last-modified
format:
  html:
    embed-resources: true
    toc: true
execute:
  echo: false
  warning: false
---

The project report: it reads the files in \`analysis/output/\` and renders
the figures and tables from them, so the numbers here cannot disagree with
the files. Render it with \`quarto render report.qmd\`.

## Samples

\`\`\`{r}
samples <- read.delim("config/samples.tsv")
knitr::kable(samples)
\`\`\`

## Results

## Decisions

See \`config/decisions.md\`.
EOF

cat > .gitignore <<'EOF'
# Data and results never go into Git (learn/data_management.qmd); the config, scripts,
# sample sheet, decision log, recipe and report do.
raw/
analysis/data/
analysis/output/*
!analysis/output/README.md
logs/*.out
logs/*.err
*.bam
*.bai
*.cram
*.fastq.gz
*.fq.gz
*.vcf.gz
*.rds
*.RData
*.h5
*.h5ad
.Rhistory
.Rproj.user/
.quarto/
report_files/
report.html
__pycache__/
.DS_Store
EOF
touch logs/.gitkeep analysis/provenance/.gitkeep
printf '# Outputs\n\nTables and figures for %s. Not in Git; archived with the provenance folder.\n' "${name}" > analysis/output/README.md

cat > README.md <<EOF
# ${name}

**Question:** (one or two sentences)
**People:** (who runs it, who to ask) · **Started:** ${today}

## Layout

| Path | What | Keep? |
|---|---|---|
| \`config/config.sh\` | every setting | Git |
| \`config/samples.tsv\` | the sample sheet, one row per sample | Git |
| \`config/decisions.md\` | the decision log | Git |
| \`environment.yml\` | the software recipe (+ \`environment.lock.txt\`) | Git |
| \`scripts/\` | batch scripts, one per step | Git |
| \`raw/\` | links to the raw deliveries | never copied |
| \`analysis/data/\` | intermediate objects | regenerable |
| \`analysis/output/\` | tables and figures | archive |
| \`analysis/provenance/\` | what was run, with which versions | archive |
| \`report.qmd\` | the report | Git |

## State

(Updated before every hand-over: what is done, what is open, the files that matter.)
EOF

if [ "${git}" = 1 ] && command -v git >/dev/null 2>&1; then
  git init -q -b main 2>/dev/null || { git init -q; git checkout -q -b main; }
  git add -A
  git -c user.name="${GIT_AUTHOR_NAME:-$(git config user.name || echo "${USER:-lab}")}" \
      -c user.email="${GIT_AUTHOR_EMAIL:-$(git config user.email || echo "${USER:-lab}@uoregon.edu")}" \
      commit -q -m "Project layout from tools/new_project.sh" && echo "git: first commit made"
fi
echo "created ${dir}"
echo "next: edit config/config.sh and config/samples.tsv, build environment.yml, then push to GitHub"
