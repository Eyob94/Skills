#!/usr/bin/env bash
# inventory.sh — read-only repository inventory for the `index` skill.
#
# Usage:   bash inventory.sh [REPO_ROOT]
# Output:  plain text on stdout, one "## SECTION" block per category.
# Effects: none. Reads the file tree and git metadata only. Writes nothing
#          except a temp directory that is removed on exit.
# Compat:  bash 3.2+ (macOS default), GNU and BSD userlands.

set -u

ROOT="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$ROOT" || { echo "ERROR: cannot cd to $ROOT" >&2; exit 1; }
ROOT="$(pwd)"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/mem-inventory.XXXXXX")" || exit 1
trap 'rm -rf "$TMP"' EXIT

LIST_CAP=150   # max lines printed per list section

# Paths that are never source, even when committed.
ALWAYS_EXCLUDE='(^|/)(\.git|\.mem|node_modules|bower_components|jspm_packages|vendor|third_party|__pycache__|\.venv|venv)(/|$)|\.min\.(js|css)$|\.map$|(^|/)(package-lock\.json|yarn\.lock|pnpm-lock\.yaml|bun\.lockb|Cargo\.lock|poetry\.lock|uv\.lock|Pipfile\.lock|composer\.lock|Gemfile\.lock|go\.sum|mix\.lock|pubspec\.lock|Podfile\.lock|packages\.lock\.json|gradle\.lockfile)$'
# Extra exclusions used only when there is no git (no .gitignore to rely on).
NOGIT_PRUNE_DIRS='.git .mem node_modules bower_components vendor third_party __pycache__ .venv venv .mypy_cache .pytest_cache .tox .ruff_cache dist build out target .next .nuxt .svelte-kit .turbo .cache coverage .gradle .idea .vscode Pods DerivedData .terraform .dart_tool'

cap() { # cap <file> : print first LIST_CAP lines, then a count of the rest
  local n; n=$(wc -l < "$1" | tr -d ' ')
  if [ "$n" -eq 0 ]; then echo "(none)"; return; fi
  head -n "$LIST_CAP" "$1"
  if [ "$n" -gt "$LIST_CAP" ]; then echo "... ($((n - LIST_CAP)) more)"; fi
}

# ---------------------------------------------------------------- REPO
IS_GIT=no
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then IS_GIT=yes; fi

echo "## REPO"
echo "root: $ROOT"
echo "root_name: $(basename "$ROOT")"
echo "git: $IS_GIT"
if [ "$IS_GIT" = yes ]; then
  echo "head_commit: $(git rev-parse HEAD 2>/dev/null || echo none)"
  echo "branch: $(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo none)"
  echo "uncommitted_changes: $(git status --porcelain 2>/dev/null | grep -cv '^?? \.mem/' | tr -d ' ')"
  echo "commit_count: $(git rev-list --count HEAD 2>/dev/null || echo 0)"
  echo "first_commit_date: $(git log --reverse --format=%cs 2>/dev/null | head -n 1)"
  echo "last_commit_date: $(git log -1 --format=%cs 2>/dev/null)"
else
  echo "head_commit: none"
fi
echo

# ---------------------------------------------------------------- FILE LIST
if [ "$IS_GIT" = yes ]; then
  git ls-files -co --exclude-standard 2>/dev/null
else
  PRUNE=""
  for d in $NOGIT_PRUNE_DIRS; do PRUNE="$PRUNE -name $d -o"; done
  PRUNE="${PRUNE% -o}"
  # shellcheck disable=SC2086
  find . \( -type d \( $PRUNE \) -prune \) -o -type f -print 2>/dev/null | sed 's|^\./||'
fi | grep -Ev "$ALWAYS_EXCLUDE" | while IFS= read -r f; do
  [ -f "$f" ] && printf '%s\n' "$f"
done | LC_ALL=C sort > "$TMP/files"

TOTAL_FILES=$(wc -l < "$TMP/files" | tr -d ' ')

# ---------------------------------------------------------------- LANGUAGES
# lang.tsv: language <TAB> kind <TAB> path      (kind = code | markup | data | docs)
awk -F'\t' '
function base(p,  a, n) { n = split(p, a, "/"); return a[n] }
{
  p = $0; b = base(p); lb = tolower(b); ext = ""
  if (match(lb, /\.[a-z0-9+_-]+$/)) ext = substr(lb, RSTART + 1)
  lang = ""; kind = "code"
  if (lb == "dockerfile" || lb ~ /^dockerfile\./ || ext == "dockerfile") { lang = "Dockerfile"; kind = "data" }
  else if (lb == "makefile" || lb == "gnumakefile" || ext == "mk") { lang = "Makefile"; kind = "data" }
  else if (lb == "jenkinsfile") { lang = "Groovy"; kind = "data" }
  else if (ext == "ts" || ext == "mts" || ext == "cts") lang = "TypeScript"
  else if (ext == "tsx") lang = "TypeScript (TSX)"
  else if (ext == "js" || ext == "mjs" || ext == "cjs") lang = "JavaScript"
  else if (ext == "jsx") lang = "JavaScript (JSX)"
  else if (ext == "py" || ext == "pyi") lang = "Python"
  else if (ext == "ipynb") lang = "Jupyter Notebook"
  else if (ext == "rs") lang = "Rust"
  else if (ext == "go") lang = "Go"
  else if (ext == "java") lang = "Java"
  else if (ext == "kt" || ext == "kts") lang = "Kotlin"
  else if (ext == "scala" || ext == "sc") lang = "Scala"
  else if (ext == "groovy" || ext == "gradle") lang = "Groovy"
  else if (ext == "clj" || ext == "cljs" || ext == "cljc" || ext == "edn") lang = "Clojure"
  else if (ext == "cs") lang = "C#"
  else if (ext == "fs" || ext == "fsx") lang = "F#"
  else if (ext == "vb") lang = "Visual Basic"
  else if (ext == "c" || ext == "h") lang = "C"
  else if (ext == "cc" || ext == "cpp" || ext == "cxx" || ext == "hpp" || ext == "hh" || ext == "hxx") lang = "C++"
  else if (ext == "m" || ext == "mm") lang = "Objective-C"
  else if (ext == "swift") lang = "Swift"
  else if (ext == "dart") lang = "Dart"
  else if (ext == "rb" || ext == "rake" || lb == "gemfile" || lb == "rakefile") lang = "Ruby"
  else if (ext == "php") lang = "PHP"
  else if (ext == "ex" || ext == "exs") lang = "Elixir"
  else if (ext == "erl" || ext == "hrl") lang = "Erlang"
  else if (ext == "hs") lang = "Haskell"
  else if (ext == "ml" || ext == "mli") lang = "OCaml"
  else if (ext == "lua") lang = "Lua"
  else if (ext == "pl" || ext == "pm") lang = "Perl"
  else if (ext == "r") lang = "R"
  else if (ext == "jl") lang = "Julia"
  else if (ext == "zig") lang = "Zig"
  else if (ext == "nim") lang = "Nim"
  else if (ext == "sol") lang = "Solidity"
  else if (ext == "sh" || ext == "bash" || ext == "zsh") lang = "Shell"
  else if (ext == "ps1" || ext == "psm1") lang = "PowerShell"
  else if (ext == "sql") lang = "SQL"
  else if (ext == "vue") lang = "Vue"
  else if (ext == "svelte") lang = "Svelte"
  else if (ext == "astro") lang = "Astro"
  else if (ext == "tf" || ext == "hcl") lang = "HCL (Terraform)"
  else if (ext == "proto") lang = "Protocol Buffers"
  else if (ext == "graphql" || ext == "gql") lang = "GraphQL"
  else if (ext == "prisma") lang = "Prisma Schema"
  else if (ext == "html" || ext == "htm") { lang = "HTML"; kind = "markup" }
  else if (ext == "css") { lang = "CSS"; kind = "markup" }
  else if (ext == "scss" || ext == "sass") { lang = "SCSS"; kind = "markup" }
  else if (ext == "less") { lang = "Less"; kind = "markup" }
  else if (ext == "hbs" || ext == "handlebars" || ext == "ejs" || ext == "pug" || ext == "jinja" || ext == "j2" || ext == "erb" || ext == "twig" || ext == "liquid") { lang = "Template"; kind = "markup" }
  else if (ext == "json" || ext == "jsonc" || ext == "json5") { lang = "JSON"; kind = "data" }
  else if (ext == "yaml" || ext == "yml") { lang = "YAML"; kind = "data" }
  else if (ext == "toml") { lang = "TOML"; kind = "data" }
  else if (ext == "xml" || ext == "xsd") { lang = "XML"; kind = "data" }
  else if (ext == "ini" || ext == "cfg" || ext == "conf") { lang = "INI/Config"; kind = "data" }
  else if (ext == "csv" || ext == "tsv") { lang = "CSV"; kind = "data" }
  else if (ext == "md" || ext == "mdx") { lang = "Markdown"; kind = "docs" }
  else if (ext == "rst") { lang = "reStructuredText"; kind = "docs" }
  else if (ext == "adoc") { lang = "AsciiDoc"; kind = "docs" }
  else if (ext == "txt") { lang = "Text"; kind = "docs" }
  if (lang != "") print lang "\t" kind "\t" p
}' "$TMP/files" > "$TMP/lang.tsv"

# Line counts (one awk per xargs batch; empty files simply produce no entry).
cut -f3 "$TMP/lang.tsv" | tr '\n' '\0' | xargs -0 awk '{ n[FILENAME]++ } END { for (f in n) print f "\t" n[f] }' 2>/dev/null > "$TMP/lines.tsv"

echo "## LANGUAGES"
echo "Columns: language | kind | files | lines | percent_of_code_lines   (percent is computed over kind=code only)"
awk -F'\t' '
NR == FNR { lines[$1] = $2; next }
{
  l = $1; k = $2; key = l "\t" k
  files[key]++; ln = (($3 in lines) ? lines[$3] : 0); cnt[key] += ln
  if (k == "code") codetotal += ln
}
END {
  for (key in files) {
    split(key, a, "\t")
    pct = (a[2] == "code" && codetotal > 0) ? sprintf("%.1f%%", 100 * cnt[key] / codetotal) : "-"
    printf "%s | %s | %d | %d | %s\n", a[1], a[2], files[key], cnt[key], pct
  }
}' "$TMP/lines.tsv" "$TMP/lang.tsv" | sort -t'|' -k4,4nr
echo "total_files_listed: $TOTAL_FILES"
echo "total_code_files: $(awk -F'\t' '$2=="code"' "$TMP/lang.tsv" | wc -l | tr -d ' ')"
echo

# ---------------------------------------------------------------- HELPERS
section() { # section <TITLE> <extended-regex matched against the path>
  echo "## $1"
  grep -Ei "$2" "$TMP/files" > "$TMP/section" || true
  cap "$TMP/section"
  echo
}

# ---------------------------------------------------------------- SECTIONS
section "MANIFESTS" '(^|/)(package\.json|pnpm-workspace\.yaml|lerna\.json|nx\.json|turbo\.json|rush\.json|deno\.jsonc?|bunfig\.toml|pyproject\.toml|setup\.py|setup\.cfg|requirements[^/]*\.(txt|in)|Pipfile|environment\.ya?ml|Cargo\.toml|go\.mod|go\.work|pom\.xml|build\.gradle(\.kts)?|settings\.gradle(\.kts)?|build\.sbt|project\.clj|deps\.edn|Gemfile|[^/]+\.gemspec|composer\.json|[^/]+\.(csproj|fsproj|vbproj|sln)|Directory\.Packages\.props|mix\.exs|rebar\.config|pubspec\.yaml|Package\.swift|Podfile|[^/]+\.podspec|CMakeLists\.txt|conanfile\.(txt|py)|vcpkg\.json|meson\.build|[^/]+\.cabal|stack\.yaml|dune-project|build\.zig|DESCRIPTION|Project\.toml)$'

echo "## LOCKFILES"
if [ "$IS_GIT" = yes ]; then git ls-files -co --exclude-standard; else find . -type f -not -path '*/node_modules/*' -not -path './.git/*' | sed 's|^\./||'; fi 2>/dev/null \
  | grep -Ei '(^|/)(package-lock\.json|yarn\.lock|pnpm-lock\.yaml|bun\.lockb|Cargo\.lock|poetry\.lock|uv\.lock|Pipfile\.lock|composer\.lock|Gemfile\.lock|go\.sum|mix\.lock|pubspec\.lock|Podfile\.lock|packages\.lock\.json|gradle\.lockfile)$' \
  | grep -Ev '(^|/)(node_modules|vendor)/' > "$TMP/locks" || true
cap "$TMP/locks"
echo

section "TOOLCHAIN_AND_LANGUAGE_CONFIG" '(^|/)(\.nvmrc|\.node-version|\.tool-versions|\.python-version|\.ruby-version|\.java-version|\.sdkmanrc|rust-toolchain(\.toml)?|global\.json|tsconfig[^/]*\.json|jsconfig\.json|babel\.config\.[a-z]+|\.babelrc|mypy\.ini|\.mypy\.ini|pyrightconfig\.json|tox\.ini|\.editorconfig|\.eslintrc[^/]*|eslint\.config\.[a-z]+|\.prettierrc[^/]*|prettier\.config\.[a-z]+|biome\.jsonc?|ruff\.toml|\.ruff\.toml|\.flake8|\.pylintrc|\.rubocop\.yml|rustfmt\.toml|\.rustfmt\.toml|clippy\.toml|\.golangci\.ya?ml|\.swiftlint\.yml|detekt\.yml|\.clang-format|\.clang-tidy|checkstyle[^/]*\.xml|\.stylelintrc[^/]*|\.pre-commit-config\.yaml|lefthook\.yml|\.husky/[^/]+)$'

section "ENTRY_POINT_CANDIDATES" '(^|/)(main|index|app|server|cli|program|bootstrap|entry|wsgi|asgi|manage|__main__|lib|mod)\.(ts|tsx|js|jsx|mjs|cjs|py|rs|go|java|kt|cs|rb|php|ex|exs|swift|dart|c|cc|cpp)$|(^|/)cmd/[^/]+/main\.go$|(^|/)bin/[^/]+$|(^|/)(Program|Startup)\.cs$|(^|/)(src/)?(pages|app)/(_app|layout|page)\.(tsx|jsx|ts|js)$|(^|/)Procfile$'

section "INFRA_CI_DEPLOY" '(^|/)(Dockerfile[^/]*|[^/]*\.dockerfile|docker-compose[^/]*\.ya?ml|compose[^/]*\.ya?ml|\.dockerignore|Procfile|Makefile|Taskfile\.ya?ml|justfile|Justfile|Jenkinsfile|\.gitlab-ci\.yml|azure-pipelines\.yml|bitbucket-pipelines\.yml|cloudbuild\.ya?ml|buildspec\.yml|appveyor\.yml|\.travis\.yml|serverless\.ya?ml|vercel\.json|netlify\.toml|fly\.toml|render\.yaml|railway\.(json|toml)|app\.yaml|Chart\.yaml|skaffold\.yaml|kustomization\.ya?ml|[^/]+\.tf|[^/]+\.tfvars\.example|Pulumi\.ya?ml|cdk\.json|template\.ya?ml|samconfig\.toml|wrangler\.toml|firebase\.json)$|(^|/)\.github/workflows/[^/]+\.ya?ml$|(^|/)\.circleci/|(^|/)(k8s|kubernetes|helm|charts|deploy|deployment|infra|infrastructure|terraform|ops)/'

section "SCHEMAS_MIGRATIONS_API_CONTRACTS" '(^|/)(migrations?|migrate|alembic|db/migrate|schema|schemas|prisma|drizzle|sql)/|\.(sql|prisma|proto|graphql|gql|avsc|thrift)$|(^|/)(openapi|swagger|asyncapi)[^/]*\.(ya?ml|json)$|(^|/)schema\.rb$'

section "DOMAIN_CANDIDATE_PATHS" '(^|/)(models?|entities|entity|domain|domains|core|aggregates?|value[-_]?objects|schemas?|dto|dtos|types|services?|usecases?|use[-_]cases|interactors|commands|queries|handlers?|controllers?|routes?|routers?|resolvers|api|endpoints|views|jobs|workers|tasks|events|listeners|subscribers|policies|permissions|rules|validators|workflows|sagas|features|modules)/'

section "TEST_FILES" '(^|/)(tests?|__tests__|spec|specs|e2e|integration[-_]tests?|cypress|playwright)/|(^|/)test_[^/]+\.py$|_test\.(py|go|rb|exs|dart)$|\.(test|spec)\.(ts|tsx|js|jsx|mjs|cjs)$|(Test|Tests|Spec|IT)\.(java|kt|cs|scala|swift)$|_spec\.rb$'

section "DOCS_AND_AGENT_INSTRUCTIONS" '(^|/)(README|CONTRIBUTING|ARCHITECTURE|DESIGN|CHANGELOG|SECURITY|GLOSSARY|CLAUDE|AGENTS|GEMINI|CONVENTIONS)[^/]*$|(^|/)(docs?|documentation|adr|adrs|decisions|rfcs?)/[^/]+\.(md|mdx|rst|adoc|txt)$|(^|/)\.cursorrules$|(^|/)\.cursor/rules/|(^|/)\.github/copilot-instructions\.md$'

section "ENV_TEMPLATES (safe to read for variable NAMES only)" '(^|/)\.env\.(example|sample|template|dist|defaults)$|(^|/)(example|sample)\.env$'

echo "## SENSITIVE_FILES (DO NOT READ)"
grep -Ei '(^|/)\.env(\.[^/]*)?$|\.(pem|key|p12|pfx|jks|keystore|crt|cer|der)$|(^|/)id_(rsa|dsa|ecdsa|ed25519)[^/]*$|(^|/)(credentials|secrets?|service[-_]account)[^/]*\.(json|ya?ml|toml|ini|txt)$|\.tfvars$|(^|/)(\.npmrc|\.pypirc|\.netrc|\.htpasswd)$' "$TMP/files" \
  | grep -Eiv '\.env\.(example|sample|template|dist|defaults)$' > "$TMP/sensitive" || true
cap "$TMP/sensitive"
echo

# ---------------------------------------------------------------- DIRECTORY MAP
echo "## DIRECTORY_MAP (files per directory, depth <= 2, top 80 by count)"
awk -F'/' '
NF == 1 { d["."]++; next }
{ d[$1 "/"]++; if (NF > 2) d[$1 "/" $2 "/"]++ }
END { for (k in d) print d[k] "\t" k }' "$TMP/files" | sort -k1,1nr | head -n 80 | awk -F'\t' '{ printf "%6d  %s\n", $1, $2 }'
echo

echo "## LARGEST_CODE_FILES (top 25 by lines)"
awk -F'\t' 'NR == FNR { if ($2 == "code") code[$3] = 1; next } ($1 in code) { print $2 "\t" $1 }' "$TMP/lang.tsv" "$TMP/lines.tsv" \
  | sort -k1,1nr | head -n 25 | awk -F'\t' '{ printf "%7d  %s\n", $1, $2 }'
echo

echo "## END"
