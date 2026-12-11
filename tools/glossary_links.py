#!/usr/bin/env python3
"""Link the first use of key computing terms on each page to the glossary.

Usage, from the repository root:
  python3 tools/glossary_links.py            # edit pages in place
  python3 tools/glossary_links.py --check    # list what would change, edit nothing

Only the first plain-prose use on a page is linked; code, headings, links,
front matter and table rows are left alone, and a page that already links a
term to the glossary is skipped for that term. Re-running changes nothing.
The link carries a hover text taken from the glossary's own definition.
"""
import argparse, csv, glob, re, sys

# (pattern, glossary term as written in config/glossary.tsv, pages to skip)
TERMS = [
    (r"\bPIRG\b", "PIRG (Principal Investigator Research Group)", []),
    (r"\blogin node\b", "Login node", []),
    (r"\bcompute nodes?\b", "Compute node", []),
    (r"\bpartitions?\b", "Partition", []),
    (r"\bDuck ID\b", "Duck ID", []),
    (r"\bOpen OnDemand\b", "Open OnDemand", []),
    (r"\bSSH key\b", "SSH key", []),
    (r"\bLmod\b", "Lmod", []),
    (r"(?<!from )\bscratch\b", "Scratch space", []),
    (r"\bcontainers?\b", "Container", ["skills/environments.qmd"]),
    (r"\block files?\b", "Lockfile", []),
    (r"\bprovenance\b", "Provenance", ["learn/reproducibility.qmd"]),
    (r"\bdecision log\b", "Decision log", []),
    (r"\bchecksums?\b", "Checksum", []),
    (r"\bpull requests?\b", "Pull request", []),
    (r"\bwall-clock\b", "Wall-clock time vs CPU time", []),
    (r"\bworkflow managers?\b", "Workflow manager", ["learn/reproducibility.qmd"]),
    (r"\bsymlinks?\b|\bsymbolic links?\b", "Symbolic link", []),
]

PAGES = sorted(glob.glob("skills/*.qmd") + glob.glob("learn/*.qmd"))


def term_id(term):
    slug = lambda t: "term-" + re.sub(r"[^a-z0-9]+", "-", t.lower()).strip("-")
    base = re.sub(r"\s*\(.*\)$", "", term)
    return slug(term) if base in {"Pipe"} else slug(base)


def hover(defn):
    text = re.sub(r"\[Learn more[^\]]*\]\([^)]*\)", "", defn)
    text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"[*`]", "", text).replace('"', "'").strip()
    first = re.split(r"(?<=[;.])\s", text)[0].rstrip(";.")
    return first if len(first) <= 160 else first[:157].rsplit(" ", 1)[0] + "…"


def protected_spans(line):
    """Character ranges in a line that must not be touched: code, links, link targets."""
    spans = []
    for m in re.finditer(r"`[^`]*`|\[[^\]]*\]\([^)]*\)|\]\([^)]*\)|\{[^}]*\}|<[^>]+>|\{\{<.*?>\}\}", line):
        spans.append((m.start(), m.end()))
    return spans


def link_page(path, defs):
    lines = open(path, encoding="utf-8").read().split("\n")
    text = "\n".join(lines)
    rel = "../reference/glossary.qmd"
    changed = []
    in_code = False
    fm = 0
    for (pat, term, skip) in TERMS:
        if path in skip:
            continue
        anchor = term_id(term)
        if f"glossary.qmd#{anchor}" in text:
            continue
        in_code = False; fm = 0
        for i, line in enumerate(lines):
            if line.strip() == "---" and fm < 2 and (i == 0 or fm == 1):
                fm += 1; continue
            if fm < 2:
                continue
            if line.lstrip().startswith("```"):
                in_code = not in_code; continue
            if in_code or line.lstrip().startswith(("#", "|", ":::", "<")):
                continue
            spans = protected_spans(line)
            for m in re.finditer(pat, line, flags=re.I if pat.islower() or "node" in pat else 0):
                if any(a <= m.start() < b for a, b in spans):
                    continue
                # don't link inside bold/italic markers or a word already formatted
                word = m.group(0)
                title = hover(defs[term])
                new = f'[{word}]({rel}#{anchor} "{title}")'
                lines[i] = line[:m.start()] + new + line[m.end():]
                changed.append((i + 1, word))
                break
            else:
                continue
            break
        text = "\n".join(lines)
    return text, changed


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    defs = {r["term"]: r["definition"] for r in csv.DictReader(open("config/glossary.tsv", encoding="utf-8"),
            delimiter="\t", fieldnames=["term", "sites", "definition"])}
    missing = [t for _, t, _ in TERMS if t not in defs]
    if missing:
        sys.exit(f"not in config/glossary.tsv: {missing}")
    for p in PAGES:
        text, changed = link_page(p, defs)
        for ln, w in changed:
            print(f"{p}:{ln}: {w}")
        if changed and not a.check:
            open(p, "w", encoding="utf-8").write(text)


if __name__ == "__main__":
    main()
