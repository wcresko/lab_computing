#!/usr/bin/env python3
"""tools/shared_files.py - keep the files this handbook shares with the analysis repository in step.

In plain words:
  A few files live in both this repository and lab_rnaseq_atacseq. Each has
  ONE owner, so a fix is made once, in the owner, and copied to the other:

    owned here (lab_computing)            copied into lab_rnaseq_atacseq as
      tools/run_tool.sh                     tools/run_tool.sh
      tools/positron_setup.sh               tools/positron_setup.sh
      config/delivery_record_template.txt   config/delivery_record_template.txt
      config/glossary.tsv  (core terms)     the `core` rows of config/glossary.tsv
    owned there (not copied here; the handbook links to it on GitHub)
      envs/build_envs.sh and the environment recipes

  --check lists what differs and exits 1 if anything does (run it from the
  analysis repository's preflight, or by hand before a release); --sync
  copies the owned files across and rewrites the core glossary rows there,
  keeping that file's tags and its single-cell and bulk terms. Review and
  commit the result in the analysis repository as usual.

Usage, from this repository's root:
  python3 tools/shared_files.py --check ../lab_rnaseq_atacseq
  python3 tools/shared_files.py --sync  ../lab_rnaseq_atacseq
"""
import csv, io, os, shutil, sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILES = [("tools/run_tool.sh", "tools/run_tool.sh"),
         ("tools/positron_setup.sh", "tools/positron_setup.sh"),
         ("config/delivery_record_template.txt", "config/delivery_record_template.txt")]
GLOSSARY = ("config/glossary.tsv", "config/glossary.tsv")


def read_tsv(path):
    with open(path, encoding="utf-8", newline="") as f:
        text = f.read()
    rows = list(csv.reader(io.StringIO(text), delimiter="\t", quoting=csv.QUOTE_NONE))
    return rows[0], rows[1:]


def glossary_diff(ours, theirs):
    """core terms whose definition differs or that are missing there: {term: our definition}"""
    _, a = read_tsv(ours)
    _, b = read_tsv(theirs)
    there = {r[0]: r for r in b}
    return {r[0]: r[2] for r in a if r[0] not in there or there[r[0]][2] != r[2]}


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in ("--check", "--sync"):
        print(__doc__); sys.exit(2)
    mode, other = sys.argv[1], os.path.abspath(sys.argv[2])
    if not os.path.isdir(other):
        sys.exit(f"no such folder: {other}")
    changed = 0
    for src, dst in FILES:
        a, b = os.path.join(HERE, src), os.path.join(other, dst)
        same = os.path.exists(b) and open(a, "rb").read() == open(b, "rb").read()
        if same:
            print(f"  same     {dst}")
            continue
        changed += 1
        if mode == "--sync":
            shutil.copy2(a, b); print(f"  copied   {src} -> {dst}")
        else:
            print(f"  DIFFERS  {dst}")
    g_ours, g_theirs = (os.path.join(HERE, GLOSSARY[0]), os.path.join(other, GLOSSARY[1]))
    diff = glossary_diff(g_ours, g_theirs)
    if not diff:
        print(f"  same     {GLOSSARY[1]} (core terms)")
    else:
        changed += 1
        if mode == "--check":
            print(f"  DIFFERS  {GLOSSARY[1]}: {len(diff)} core terms ({', '.join(sorted(diff)[:6])}{', ...' if len(diff) > 6 else ''})")
        else:
            header, rows = read_tsv(g_theirs)
            seen = set()
            for r in rows:
                if r[0] in diff:
                    r[2] = diff[r[0]]; seen.add(r[0])
            for term, definition in diff.items():
                if term not in seen:
                    rows.append([term, "core,sc,bulk", definition])
            with open(g_theirs, "w", encoding="utf-8", newline="") as f:
                f.write("\n".join("\t".join(r) for r in [header] + rows) + "\n")
            print(f"  updated  {GLOSSARY[1]}: {len(diff)} core terms; regenerate its glossaries (tools/glossary_build.py)")
    if mode == "--check":
        print("SHARED-OK" if not changed else "SHARED-DIFFER: run python3 tools/shared_files.py --sync <analysis repo> from lab_computing")
        sys.exit(1 if changed else 0)


main()
