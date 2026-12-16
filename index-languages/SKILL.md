---
name: index-languages
description: Writes `.mem/languages.md` (language breakdown, versions, compiler settings, linters/formatters, idioms) for the codebase indexer. Invoked by the `index` skill; use directly only to regenerate that one file.
---

# index-languages -> `.mem/languages.md`

Before starting, read `../index/rules.md` (relative to this file) and obey it. If `.mem/.inventory.txt` is missing, run `bash ../index/scripts/inventory.sh "$REPO_ROOT" > "$REPO_ROOT/.mem/.inventory.txt"`. Write ONLY `.mem/languages.md`.

**Read:**
- inventory `LANGUAGES`
- every file in `TOOLCHAIN_AND_LANGUAGE_CONFIG`
- every manifest
- every Dockerfile and CI workflow in `INFRA_CI_DEPLOY`
- the per-module samples from the reading budget

**Version sources** (check all of them, in this order):
- `.tool-versions`, `.nvmrc`, `.node-version`, `package.json` `engines`
- `.python-version`, `requires-python`
- `rust-toolchain(.toml)`, Cargo `rust-version` and `edition`
- `go.mod` `go` and `toolchain`
- Maven/Gradle source/target/toolchain, `global.json`, `<TargetFramework>`
- `.ruby-version`
- Dockerfile `FROM` tags, CI `setup-*` action inputs

List every source you find. If sources disagree, list each one and add an Open Question.

## Output: `# Languages`, then these sections, verbatim and in order
1. `## Breakdown`
   - First line: `Source: .mem/.inventory.txt`.
   - Then the table `Language | Kind | Files | Lines | % of code lines`, one row per inventory `LANGUAGES` line, in the same order with the same numbers.
2. `## Primary Languages`
   - One bullet for each `code` language with ≥ 20% of code lines. If no language reaches 20%, the single largest.
   - Each bullet gives the share and the modules written in that language.
3. `## Versions and Toolchains`
   - Table `Language | Required version | Declared in`.
   - Write `Not pinned` when no source declares a version.
4. `## Compiler and Interpreter Settings`
   - Bullets naming each setting that changes how code must be written, with its value and the config line, for example:
     - TS `strict`, `target`, `module`, `paths` aliases, `noUncheckedIndexedAccess`
     - mypy/pyright strictness
     - Rust edition, `#![deny]` lints, Cargo features
     - Go build tags
     - Java/Kotlin compiler flags
5. `## Linting and Formatting`
   - Table `Tool | Language | Config | Notable rules`.
   - Notable rules are ONLY rules that are customized or enabled beyond the defaults, cited to their line.
6. `## Language Usage`
   - One `### <language>` per primary language.
   - Bullets cover the idioms observed in the files you read: async style, type-annotation coverage (state it as `N of M sampled files fully annotated`), generics, macros, decorators, error-return style, module system (ESM/CJS), null handling.
   - Each bullet is cited.
7. `## Polyglot Boundaries`
   - How the languages interact: separate services, FFI/bindings, codegen (for example proto -> TS), embedded SQL, templates.
   - Each item is cited.
8. `## Open Questions`

## Done when
- All eight headings are present.
- Every Breakdown number equals the inventory value.
- Every other bullet or table row has a reference.
