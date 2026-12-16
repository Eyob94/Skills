---
name: index-packages
description: Writes `.mem/packages.md` (every direct dependency of every manifest, with version, scope, purpose and a usage site) for the codebase indexer. Invoked by the `index` skill; use directly only to regenerate that one file.
---

# index-packages -> `.mem/packages.md`

Before starting, read `../index/rules.md` (relative to this file) and obey it. If `.mem/.inventory.txt` is missing, run `bash ../index/scripts/inventory.sh "$REPO_ROOT" > "$REPO_ROOT/.mem/.inventory.txt"`. Write ONLY `.mem/packages.md`.

**Read:** every file in `MANIFESTS`, in full.

**Lockfiles** (`LOCKFILES`) are large, so never read one in full. Look up each package's resolved version with a targeted search: `package-lock.json` `grep -n -A3 '"node_modules/<pkg>"'`; `pnpm-lock.yaml` `grep -n "<pkg>@"`; `yarn.lock` `grep -n -A2 '^"\?<pkg>@'`; `Cargo.lock`/`uv.lock`/`poetry.lock` `grep -n -A1 'name = "<pkg>"'`; `go.sum` `grep -n '^<module> '`; `Gemfile.lock` `grep -n '^    <gem> ('`; `composer.lock` `grep -n -A3 '"name": "<pkg>"'`; `packages.lock.json` `grep -n -A3 '"<pkg>"'`; `mix.lock` `grep -n '"<pkg>"'`; `pubspec.lock` `grep -n -A5 '^  <pkg>:'`.

## Scope mapping (use exactly these values)
- `runtime`:
  - npm `dependencies`
  - Python `[project].dependencies`, `requirements.txt`, the Poetry main group
  - Cargo `[dependencies]`
  - go.mod `require` (non-`// indirect` only)
  - Maven/Gradle `compile`/`implementation`/`api`
  - the Gemfile default group, Composer `require`, NuGet `PackageReference`
- `dev`:
  - npm `devDependencies`
  - Python `dev`/`test` groups or extras, `requirements-dev*.txt`
  - Cargo `[dev-dependencies]`
  - Gradle/Maven `test*`
  - Gemfile `:development`/`:test`, Composer `require-dev`
- `build`: Cargo `[build-dependencies]`, Python `[build-system].requires`.
- `peer`: npm `peerDependencies`.
- `optional`: npm `optionalDependencies`, Python optional extras that are not dev/test.

## Output: `# Packages`, then these sections, verbatim and in order
1. `## Summary`, with exactly three bullets:
   - `Package managers: <name (lockfile path | no lockfile)>, ...`
   - `Manifests: <n>`
   - `Direct dependencies: <n runtime>, <n dev>, <n build>, <n peer>, <n optional>`
2. `## Internal Packages`
   - Table `Package | Path | Depends on (internal)` listing only workspace/monorepo packages and the internal packages each one depends on.
3. `## <manifest path>`
   - One such section per manifest, in inventory order. Its first line is the reference `` `<manifest path>` ``.
   - Then the table `Package | Declared | Resolved | Scope | Purpose | Used in`, one row per direct dependency, sorted by Scope (runtime, peer, optional, build, dev) and then alphabetically. Columns:
     - Declared: the exact version spec from the manifest.
     - Resolved: the lockfile version, or `-` if there is no lockfile or no match.
     - Purpose: ≤ 12 words, from the package's well-known role or its observed use here; `Unknown` if neither is known.
     - Used in: the first import site, found with `git grep -n -m1 -E '<import regex>'`. For tools with no import, give the script, config or CI line that invokes them. If nothing is found, write `No usage found`.
   - Import regexes: JS/TS `from ['"]<pkg>(/|['"])|require\(['"]<pkg>`; Python `^\s*(import|from) <module>\b` (the module name may differ from the package name); Rust `\b<crate_with_underscores>::`; Go `"<module path>`; Java/Kotlin `^import <group>`; Ruby `require ['"]<gem>`; PHP `use <Vendor>\\`; C# `^using <Namespace>`.
4. `## Open Questions`

## Done when
- Every direct dependency of every manifest has exactly one row.
- Counts in Summary equal the number of rows.
