#!/usr/bin/env bash
# verify.sh — validate the .mem/ output of the `index` skill.
#
# Usage:  bash verify.sh [REPO_ROOT]
# Exit:   0 when every check passes, 1 otherwise. Each failure is printed as
#         "FAIL <file>: <reason>". Read-only.
# Compat: bash 3.2+, BSD and GNU userlands.

set -u
ROOT="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$ROOT" || { echo "FAIL: cannot cd to $ROOT"; exit 1; }
MEM=".mem"
FAILS=0
fail() { echo "FAIL $1: $2"; FAILS=$((FAILS + 1)); }

# file|max_lines (0 = unlimited)|required headings in order, separated by ';'
# A heading ending in ':' is matched as a prefix; every other heading must match the whole line.
SPECS='index.md|80|# Codebase Index:;## Summary;## Files;## Read Order for Agents
languages.md|600|# Languages;## Breakdown;## Primary Languages;## Versions and Toolchains;## Compiler and Interpreter Settings;## Linting and Formatting;## Language Usage;## Polyglot Boundaries;## Open Questions
packages.md|0|# Packages;## Summary;## Internal Packages;## Open Questions
frameworks.md|600|# Frameworks;## Summary;## Open Questions
architecture.md|600|# Architecture;## Summary;## System Type;## Directory Map;## Components;## Component Diagram;## Entry Points;## Request and Data Flow;## Data Storage;## External Integrations;## Configuration;## Build, Run and Deploy;## Testing Layout;## Open Questions
business-logic.md|600|# Business Logic;## Domain Summary;## Glossary;## Domain Entities;## Core Workflows;## Business Rules and Invariants;## State Machines;## Roles and Permissions;## Calculations and Algorithms;## Background and Scheduled Processes;## Domain Events;## Open Questions
patterns.md|600|# Patterns;## Summary;## Architectural Patterns;## Design Patterns;## Code Organization and Naming;## Error Handling;## Logging and Observability;## Validation;## Data Access;## Dependency Injection and Wiring;## Async and Concurrency;## State Management;## API Conventions;## Testing Patterns;## Security Patterns;## How-To Recipes;## Inconsistencies;## Open Questions'

[ -f "$MEM/.inventory.txt" ] || fail ".inventory.txt" "missing"

echo "$SPECS" | while IFS='|' read -r name max heads; do
  f="$MEM/$name"
  if [ ! -f "$f" ]; then echo "FAIL $name: missing"; continue; fi

  # 1. size
  n=$(awk 'END { print NR }' "$f")
  if [ "$max" -gt 0 ] && [ "$n" -gt "$max" ]; then echo "FAIL $name: $n lines > limit $max"; fi

  # 2. required headings present and in order (headings inside ``` fences are ignored)
  awk -v heads="$heads" -v name="$name" '
    BEGIN { nh = split(heads, H, ";"); want = 1 }
    /^```/ { fence = !fence; next }
    fence { next }
    want <= nh {
      h = H[want]
      if ((h ~ /:$/ && index($0, h) == 1) || $0 == h) want++
    }
    END { for (i = want; i <= nh; i++) print "FAIL " name ": required heading missing or out of order: " H[i] }
  ' "$f"

  # 3. empty sections: a "##"/"###" heading with no body before the next heading of the same
  #    or higher level (or EOF). A deeper sub-heading counts as body.
  awk -v name="$name" '
    function lvl(s) { match(s, /^#+/); return RLENGTH }
    /^```/ { fence = !fence }
    !fence && /^#{1,3} / {
      l = lvl($0)
      if (open && !body && l <= olvl) print "FAIL " name ": empty section (write \"None found.\"): " open
      open = (l >= 2) ? $0 : ""; olvl = l; body = 0; next
    }
    NF { body = 1 }
    END { if (open && !body) print "FAIL " name ": empty section (write \"None found.\"): " open }
  ' "$f"

  # 4. unfilled template placeholders outside code spans and fences
  awk -v name="$name" '
    /^```/ { fence = !fence; next }
    fence { next }
    { line = $0; gsub(/`[^`]*`/, "", line)
      if (match(line, /<[a-z][a-z0-9 ,|._-]*>/)) print "FAIL " name ":" NR ": unfilled placeholder " substr(line, RSTART, RLENGTH) }
  ' "$f"

  # 5. evidence references `path:N` or `path:N-M` must resolve
  grep -oE '`[^` ]+:[0-9]+(-[0-9]+)?`' "$f" | tr -d '`' | sort -u | while IFS= read -r ref; do
    case "$ref" in *://*) continue ;; esac
    path="${ref%:*}"; range="${ref##*:}"
    start="${range%-*}"; end="${range#*-}"
    if [ ! -f "$path" ]; then echo "FAIL $name: reference to missing file: $ref"; continue; fi
    total=$(awk 'END { print NR }' "$path")
    if [ "$start" -lt 1 ] || [ "$end" -lt "$start" ] || [ "$end" -gt "$total" ]; then
      echo "FAIL $name: line out of range ($path has $total lines): $ref"
    fi
  done

  # 6. secret-shaped strings
  grep -nE 'AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{36}|xox[abprs]-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{35}|[a-z][a-z0-9+.-]*://[^/ :@`]+:[^/ @`]+@' "$f" \
    | cut -d: -f1 | sed "s|^|FAIL $name: possible secret on line |"
done > "${TMPDIR:-/tmp}/mem-verify.$$"

# 7. index.md frontmatter keys
if [ -f "$MEM/index.md" ]; then
  for k in schema_version generated_at generator repo_root_name git_commit git_branch working_tree_dirty mode last_regenerated source_files; do
    awk 'NR == 1 && $0 != "---" { exit 1 } NR > 1 && $0 == "---" { exit } { print }' "$MEM/index.md" | grep -q "^$k:" \
      || echo "FAIL index.md: frontmatter key missing: $k" >> "${TMPDIR:-/tmp}/mem-verify.$$"
  done
fi

cat "${TMPDIR:-/tmp}/mem-verify.$$"
FAILS=$((FAILS + $(wc -l < "${TMPDIR:-/tmp}/mem-verify.$$" | tr -d ' ')))
rm -f "${TMPDIR:-/tmp}/mem-verify.$$"

if [ "$FAILS" -eq 0 ]; then echo "PASS: .mem/ verified"; exit 0; fi
echo "TOTAL FAILURES: $FAILS"; exit 1
