---
name: index-frameworks
description: Writes `.mem/frameworks.md` (each framework's category, version, role, configuration and the conventions this codebase follows with it) for the codebase indexer. Invoked by the `index` skill; use directly only to regenerate that one file.
---

# index-frameworks -> `.mem/frameworks.md`

Before starting, read `../index/rules.md` (relative to this file) and obey it. If `.mem/.inventory.txt` is missing, run `bash ../index/scripts/inventory.sh "$REPO_ROOT" > "$REPO_ROOT/.mem/.inventory.txt"`. Write ONLY `.mem/frameworks.md`.

**Input:** `.mem/packages.md`. If it is missing or older than `.mem/.inventory.txt`, run `index-packages` first.

**Select frameworks:**
- Take every row of `packages.md` whose package belongs to a framework category in `rules.md`.
- Collapse a framework and its own plugins or sub-packages into one entry, named after the core package. Examples: `@nestjs/*` -> NestJS; `@tanstack/react-query` stays separate from React; `pytest-*` plugins -> pytest.
- Also include toolchain-level frameworks that have no manifest entry but whose config file appears in the inventory, such as a Gradle Android plugin or a .NET SDK type in a `.csproj` `Sdk=` attribute.

**Read, for each framework:**
- Its config files: any file in `TOOLCHAIN_AND_LANGUAGE_CONFIG` or the repo root whose name starts with the framework's name. Examples: `next.config.*`, `vite.config.*`, `jest.config.*`, `vitest.config.*`, `playwright.config.*`, `tailwind.config.*`, `nest-cli.json`, `angular.json`, `pytest.ini`, `[tool.pytest]`, `alembic.ini`, `settings.py`, `config/application.rb`, `application.yml`.
- 3 usage sites from `git grep -n -m3 -E '<import regex>'` (import regexes are in `index-packages`), opened ±30 lines.
- The framework-specific convention locations, for example: `app/` or `pages/` routing, `@Controller` and `@Module` decorators, Django `urls.py`/`models.py`, Rails `config/routes.rb`/`app/models`, Spring `@RestController`/`@Entity`, the Axum/Actix `Router`, Gin/Echo route groups, FastAPI `APIRouter`, Express `Router()`.

## Output: `# Frameworks`, then these sections, verbatim and in order
1. `## Summary`
   - Table `Framework | Version | Category | Used by (modules)`.
   - Version is the resolved version if known, otherwise the declared version.
2. `## <Framework> <version>`
   - One such section per framework, in Summary order. Exactly these bullets, in order:
     - `- **Category:** <one category from rules.md>`
     - `- **Role here:** <1-2 sentences on what it does in THIS codebase, cited>`
     - `- **Configured at:** <cited config paths, or "Defaults (no config file)">`
     - `- **Conventions in use:**`, followed by nested bullets, each cited. Possible topics: how routes, models, components, tests or jobs are declared; file and directory naming the framework imposes; lifecycle hooks used; middleware or plugin order.
     - `- **Extension points used:** <cited custom plugins, middleware, decorators, hooks, matchers, or "None">`
     - `- **Version-specific notes:** <cited usage that only works in this major version, or "None">`
3. `## Open Questions`

## Done when
- Every framework-category row in `packages.md` is covered by exactly one section.
- Every Conventions bullet cites a file in this repo.
