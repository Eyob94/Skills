# Indexer Rules

These rules bind the `index` skill and every `index-*` sub-skill. When a rule and a sub-skill disagree, the rule wins.

## Scope
1. Read-only on the project. MUST NOT modify, format, install, build, run or test project code, and MUST NOT edit any project file, including `.gitignore`, `CLAUDE.md` and `AGENTS.md`. Write ONLY the managed files listed in `index/SKILL.md`; each sub-skill writes ONLY its own topic file.
2. Allowed commands, ONLY: read-only git (`rev-parse`, `ls-files`, `status`, `diff`, `log`, `cat-file`, `grep`, `show`, `check-ignore`), `ls`, `find`, `grep`, `rg`, `wc`, `cat`, `head`, `tail`, `sed -n`, `awk`, `mkdir -p .mem`, and the scripts `inventory.sh` and `verify.sh`.
3. Secrets: MUST NOT open any file in the inventory's `SENSITIVE_FILES`. MUST NOT write any secret value (keys, tokens, passwords, credentialed URLs) into `.mem/`. Record environment variables by NAME only. Files in `ENV_TEMPLATES` may be read for names.

## Evidence
4. Every factual statement carries at least one reference in backticks, with the path relative to REPO_ROOT: `path:42`, `path:42-60`, `path` (whole-file claims only) or `dir/` (directory claims only). Line numbers MUST come from lines you actually read in this run.
5. A statement that the code implies but does not show directly starts with `Inferred:` and gives its basis, with references, in the same sentence. Anything weaker goes under `## Open Questions`, phrased as a question, never as a statement.
6. Describe only what exists in this repo and how THIS codebase uses it. No generic documentation, no advice, no recommendations.

## Format
7. Every heading a template marks as required appears verbatim and in order. If a section has no content, its body is exactly `None found.`
8. Text in `<angle brackets>` is an instruction: replace it. Tables keep exactly the columns given.
9. GitHub-flavored Markdown. Mermaid only for diagrams. UTC ISO 8601 for times. No emojis.
10. Size limits: `packages.md` has none; `index.md` ≤ 80 lines; every other topic file ≤ 600 lines. If a file would run over, keep the items with the most occurrences or dependents and end the cut section with `(+N more omitted)`.

## Definitions
- **Source file**: an inventory file of kind `code`.
- **Manifest**: a file in the inventory's `MANIFESTS`.
- **Direct dependency**: a package declared in a manifest. Transitive dependencies are never listed.
- **Framework**: a direct dependency in one of these categories: web/HTTP server, frontend UI, mobile/desktop app, meta-framework (SSR/SSG), ORM/ODM/query builder, test framework/runner, build tool/bundler, CSS/component library, state management, API layer (GraphQL/gRPC/tRPC/OpenAPI codegen), background jobs/queues, CLI framework, DI container, ML/data framework, IaC framework. Every other dependency is only a package.
- **Module**:
  - In a monorepo (a workspace file exists, or the same ecosystem has more than one manifest in different directories): each workspace package.
  - Otherwise: each top-level directory that contains source files.
  - A directory holding more than 60% of all source files (for example `src/`) is replaced by its child directories.
- **Business logic**: code that encodes domain rules: entities, domain validation, calculations, state transitions, authorization decisions, workflows. It is NOT plumbing, logging, serialization, HTTP parsing or generic utilities. For a library or tool, the domain is the problem it solves and the entities are its core public types.
- **Pattern**: a recurring construct found in at least 3 distinct files, or one mandated by project docs or lint config.

## Reading budget
Shared by all sub-skills. Never re-read a file already read in this run.
1. Read in full: the docs in `DOCS_AND_AGENT_INSTRUCTIONS` at depth ≤ 1. Read a deeper doc only if its headings (`grep -n '^#'`) mention architecture, design, domain or conventions.
2. Read in full: the files named in the sub-skill's **Read** line.
3. Per module, read at most the entry/index file plus one file per role, in this order, skipping absent roles: the largest model/entity/schema, the largest service/use-case, the largest route/controller/handler, one test, the module's config.
4. Targeted search: `git grep -n -E '<regex>'` (use `grep -rnE` without git). Open only ±30 lines around each match.
5. Stop reading once every required section is filled or confirmed as `None found.`

## Edge cases
- Zero source files: write every topic file with all sections `None found.`, except the `## Breakdown` section of `languages.md`.
- An inventory list ends with `... (N more)`: get the full list with `git ls-files | grep -Ei '<same pattern>'`.
- Generated code (a "generated" or "do not edit" header, or a codegen output directory): never use it as a pattern example; name its generator in architecture.md under `## Build, Run and Deploy`.
- Any situation not covered here: take the option that writes less, and record the situation under `## Open Questions`.
