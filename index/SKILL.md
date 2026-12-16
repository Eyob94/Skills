---
name: index
description: Index a codebase into `.mem/` at the repo root - architecture, business logic, languages, frameworks, packages and patterns, one Markdown file each, plus an `index.md` manifest. Use when asked to index, map or "understand" a repository, or to build, refresh or update `.mem`. Not for database or search-engine indexes.
---

# Codebase Indexer (orchestrator)

Run every step, in order. MUST / MUST NOT / ONLY are strict. First read `rules.md` in this directory; it binds this skill and every `index-*` sub-skill.
`REPO_ROOT` = output of `git rev-parse --show-toplevel`, or the current directory if that fails. `SKILL_DIR` = the directory containing this file. Managed files (the ONLY files that may be written or deleted): `.mem/index.md`, `.mem/.inventory.txt`, and the six topic files:

| Topic file | Written by sub-skill |
|---|---|
| `.mem/languages.md` | `index-languages` |
| `.mem/packages.md` | `index-packages` |
| `.mem/frameworks.md` | `index-frameworks` |
| `.mem/architecture.md` | `index-architecture` |
| `.mem/business-logic.md` | `index-business-logic` |
| `.mem/patterns.md` | `index-patterns` |

## Step 1 - Mode (first matching rule wins)
1. User asked for a full, fresh or rebuilt index -> FULL.
2. `.mem/index.md` is missing, or its frontmatter `schema_version` is not `1` -> FULL.
3. Not a git repo, or `git cat-file -e <git_commit>^{commit}` fails -> FULL.
4. `git_commit` equals `git rev-parse HEAD`, `git status --porcelain -- . ':!.mem'` prints nothing, and frontmatter `working_tree_dirty` is `false` -> UP-TO-DATE: change nothing, reply `Index is up to date at <short sha>.` and stop.
5. CHANGED = paths from `git diff --name-only <git_commit> HEAD` plus paths from `git status --porcelain`, excluding `.mem/`. If CHANGED has more than 300 paths or more than 25% of `source_files` -> FULL.
6. Otherwise -> INCREMENTAL.

FULL only: delete the managed files that exist, `.mem/index.md` first. Never touch other files in `.mem/`.
## Step 2 - Inventory
Run `mkdir -p "$REPO_ROOT/.mem" && bash "$SKILL_DIR/scripts/inventory.sh" "$REPO_ROOT" > "$REPO_ROOT/.mem/.inventory.txt"` and read the output in full. Its sections are the authoritative file lists for every sub-skill.

## Step 3 - Topic files
FULL: run all six sub-skills in table order. INCREMENTAL: run only the sub-skills triggered by a CHANGED path:
- manifest or lockfile -> `index-packages`, `index-frameworks`, `index-languages`
- path in `TOOLCHAIN_AND_LANGUAGE_CONFIG` -> `index-languages`
- path in `INFRA_CI_DEPLOY`, an entry point cited in architecture.md, or any added or deleted file -> `index-architecture`
- path in `SCHEMAS_MIGRATIONS_API_CONTRACTS` or `DOMAIN_CANDIDATE_PATHS` -> `index-business-logic`
- more than 20 changed source files -> `index-patterns`

For each topic file NOT re-run: re-read the code behind every reference that points into CHANGED, fix the line numbers and statements, and delete statements whose code is gone. Always rewrite the `## Breakdown` table of `languages.md` from the new inventory. Run a sub-skill by invoking it; if that is impossible, open `<skills dir>/<sub-skill>/SKILL.md` and follow it. If `total_code_files` > 1000 and subagents are available, you MAY run the sub-skills in parallel, one subagent per topic file, each writing ONLY its own file.

## Step 4 - Write `.mem/index.md` (always last)
Frontmatter keys, in this order: `schema_version: 1`, `generated_at` (UTC ISO 8601), `generator: index-skill`, `repo_root_name`, `git_commit` (full sha or `none`), `git_branch`, `working_tree_dirty` (`true` if inventory `uncommitted_changes` > 0, else `false`), `mode` (`full`|`incremental`), `last_regenerated` (YAML list of files written this run), `source_files` (inventory `total_code_files`).
Body headings, verbatim and in order: `# Codebase Index: <repo_root_name>`; `## Summary` (3-5 cited sentences: what the system does, system type, primary languages, main frameworks); `## Files` (table `File | Read it when you need to...`, one row per topic file); `## Read Order for Agents`, containing exactly these lines:
1. Read this file. If `git_commit` differs from `git rev-parse HEAD`, run the `index` skill or verify claims against code before relying on them.
2. Read only the topic files relevant to the task.
3. Treat every statement as a pointer: open the cited `path:line` before editing code based on it.

## Step 5 - Verify
Run `bash "$SKILL_DIR/scripts/verify.sh" "$REPO_ROOT"`. Fix every failure it reports and re-run, at most 3 attempts in total.

## Step 6 - Report, in exactly this format
```
Indexed <repo_root_name> at <short sha | no git> (<FULL | INCREMENTAL>).
Wrote: <comma-separated files written>
System: <System Type line from architecture.md>
Primary languages: <list> | Frameworks: <n> | Direct packages: <n> | Patterns: <n> | Open questions: <n>
Verification: <passed | failed: one line per remaining failure>
```
If `git check-ignore -q .mem` fails and `git ls-files .mem` prints nothing, add the line `Note: .mem/ is untracked; commit it to share it, or add it to .gitignore.`
