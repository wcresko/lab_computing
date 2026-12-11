#!/bin/bash
# tools/run_tool.sh - run any one-off command as a SLURM job instead of on the login node
#
# In plain words:
#   Talapas login nodes are shared and small; anything that takes more than a
#   few minutes or more than a few GB (a checksum over a delivery, a conda
#   build, a big tar or rsync, an R script) belongs in a job. This wraps one
#   command in `sbatch --wrap` with the lab's account and partition, so no
#   batch script is needed. It works in any folder:
#     - inside a lab pipeline checkout it reads config/config.sh (PIRG, LOGS,
#       PART_TOOLS, the *_ENV names) exactly as before;
#     - anywhere else it uses the lab defaults below, or your RUN_TOOL_* variables.
#
# Usage:
#   tools/run_tool.sh md5sum -c raw/GC3F_1234/md5sum.txt
#   tools/run_tool.sh --cpus 8 --mem 64G --time 12:00:00 Rscript analysis/fit_models.R
#   tools/run_tool.sh --env popgen-2026 Rscript summarise.R      (any env name or path)
#   tools/run_tool.sh --env r Rscript tools/compare_runs.R runA runB   (pipeline: R_ENV)
# Options before the command: --cpus N --mem SIZE --time HH:MM:SS --env NAME --name JOB
#   --partition P --dry-run (print the sbatch command, submit nothing)
# Defaults: 4 cpus, 16G, 4 h; output in ${LOGS:-./logs}/tool_<name>_<jobid>.out.
# Outside a pipeline, set these in ~/.bash_profile to change the defaults:
#   RUN_TOOL_ACCOUNT (nereus)  RUN_TOOL_PARTITION (compute)  RUN_TOOL_LOGS (./logs)
#   RUN_TOOL_MAIL (an e-mail for FAIL notices)  CONDA_MODULE (miniconda3/20260319)
# preflight: builtin WF_TOOL_ENV
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
start=$(pwd)

# --- settings: a pipeline's config when there is one, the lab defaults otherwise
pipeline=0
if [ -z "${RUN_TOOL_NO_CONFIG:-}" ] && [ -f "${here}/config/config.sh" ] && [ -d "${here}/scripts" ]; then
  export SLURM_SUBMIT_DIR="${here}/scripts"
  # shellcheck disable=SC1091
  source "${here}/config/config.sh"
  pipeline=1
fi
account="${RUN_TOOL_ACCOUNT:-${PIRG:-nereus}}"
partition="${RUN_TOOL_PARTITION:-${PART_TOOLS:-${SLURM_PARTITION:-compute}}}"
logs="${RUN_TOOL_LOGS:-${LOGS:-${start}/logs}}"
conda_module="${CONDA_MODULE:-miniconda3/20260319}"
mail="${RUN_TOOL_MAIL:-${SLURM_MAIL:-}}"

cpus=4; mem=16G; time=04:00:00; env=""; name=""; dry=0
while [ $# -gt 0 ]; do case "$1" in
  --cpus) cpus="$2"; shift 2 ;; --mem) mem="$2"; shift 2 ;; --time) time="$2"; shift 2 ;;
  --env) env="$2"; shift 2 ;; --name) name="$2"; shift 2 ;; --partition) partition="$2"; shift 2 ;;
  --dry-run) dry=1; shift ;;
  -h|--help) sed -n 2,26p "$0"; exit 0 ;;
  *) break ;; esac; done
[ $# -gt 0 ] || { sed -n 2,26p "$0"; exit 1; }

cmd="$1"; shift
# a script named relative to the pipeline root or to where you are
case "${cmd}" in
  /*) ;;
  *) if [ -e "${start}/${cmd}" ]; then cmd="${start}/${cmd}";
     elif [ "${pipeline}" = 1 ] && [ -e "${here}/${cmd}" ]; then cmd="${here}/${cmd}"; fi ;;
esac
if [ -z "${name}" ]; then                 # the script's name, also behind Rscript/python/bash
  n="${cmd}"; case "$(basename "${cmd}")" in Rscript|R|python|python3|bash|sh) [ $# -gt 0 ] && n="$1" ;; esac
  name=$(basename "${n}" | sed 's/\.[^.]*$//')
fi

# --- what the job runs: cd, (config), (environment), the command
if [ "${pipeline}" = 1 ]; then
  pre="cd ${here}/scripts && source ../config/config.sh && cd $(printf '%q' "${start}");"
else
  pre="cd $(printf '%q' "${start}");"
fi
if [ -n "${env}" ]; then
  target="${env}"
  if [ "${pipeline}" = 1 ]; then          # r | py | atac | bulk -> the config's R_ENV, PY_ENV, ...
    v=$(echo "${env}" | tr '[:lower:]' '[:upper:]')_ENV; [ "${env}" = py ] && v=PY_ENV
    [ -n "${!v:-}" ] && target="${!v}"
  fi
  pre="${pre} module load ${conda_module}; eval \"\$(conda shell.bash hook)\"; conda activate $(printf '%q' "${target}");"
fi
run=$(printf '%q' "${cmd}")
case "${cmd}" in *.sh) run="bash ${run}" ;; *.R) run="Rscript ${run}" ;; *.py) run="python ${run}" ;; esac
args=""; [ $# -gt 0 ] && args=$(printf ' %q' "$@")

opts=(--parsable --account="${account}" --partition="${partition}" --job-name="tool_${name}"
      --cpus-per-task="${cpus}" --mem="${mem}" --time="${time}" --output="${logs}/tool_${name}_%j.out")
[ -n "${mail}" ] && opts+=(--mail-type=FAIL --mail-user="${mail}")

if [ "${dry}" = 1 ]; then
  printf 'sbatch'; printf ' %q' "${opts[@]}"; printf ' --wrap=%q\n' "${pre} ${run}${args}"; exit 0
fi
mkdir -p "${logs}"
jid=$(sbatch "${opts[@]}" --wrap="${pre} ${run}${args}")
echo "job ${jid}: ${run}${args} (log ${logs}/tool_${name}_${jid}.out)"
