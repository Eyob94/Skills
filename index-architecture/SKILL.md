---
name: index-architecture
description: Writes `.mem/architecture.md` (system type, directory map, components, diagram, entry points, data flow, storage, integrations, config, build/deploy, tests) for the codebase indexer. Invoked by the `index` skill; use directly only to regenerate that one file.
---

# index-architecture -> `.mem/architecture.md`

Before starting, read `../index/rules.md` (relative to this file) and obey it. If `.mem/.inventory.txt` is missing, run `bash ../index/scripts/inventory.sh "$REPO_ROOT" > "$REPO_ROOT/.mem/.inventory.txt"`. Write ONLY `.mem/architecture.md`.

**Read:**
- inventory `DIRECTORY_MAP`, `ENTRY_POINT_CANDIDATES`, `INFRA_CI_DEPLOY`, `SCHEMAS_MIGRATIONS_API_CONTRACTS`, `ENV_TEMPLATES` and `TEST_FILES`
- every manifest's scripts/`bin`/`main`/`exports` fields
- every Dockerfile, compose file and CI workflow, in full
- the per-module samples from the reading budget

**Confirmed entry point:** an `ENTRY_POINT_CANDIDATES` file referenced by a manifest script, `main`, `bin` or `exports` field; a Dockerfile `CMD` or `ENTRYPOINT`; a Procfile; a CI job; or a framework file convention. Only confirmed entry points are listed. Read at most 20; when there are more, read the ones referenced by manifests first.

**Searches** (each regex below is run with `git grep -n -E`):
- Integrations: `https?://[a-z0-9.-]+\.(com|io|net|org|dev)` excluding docs and tests, plus SDK imports from `packages.md`.
- Env variable names: `process\.env\.|import\.meta\.env\.|os\.(getenv|environ)|env::var|std::env|os\.Getenv|System\.getenv|@Value\(|ENV\[|Environment\.GetEnvironmentVariable`
- Queues and caches: `redis|kafka|rabbit|amqp|sqs|sns|pubsub|nats|bull|celery|sidekiq`

## Output: `# Architecture`, then these sections, verbatim and in order
1. `## Summary`: 3-6 cited sentences: what the system is, its runtime shape, how it is deployed.
2. `## System Type`
   - First line: `System type: <one value>`, where the value is one of: Monolith, Modular monolith, Microservices, Serverless functions, Library/SDK, CLI tool, Frontend SPA, Full-stack web app, Mobile app, Desktop app, Data pipeline, Infrastructure-as-code, Monorepo (mixed).
   - Second line: `Internal style: <one value>`, where the value is one of: Layered, Hexagonal/Clean, MVC, MVVM, Feature-sliced, Event-driven, Pipeline, None discernible.
   - Then 1-3 cited sentences justifying both choices.
3. `## Directory Map`
   - Table `Path | Responsibility | Evidence`.
   - Rows: every top-level directory from `DIRECTORY_MAP`, plus second-level directories holding ≥ 10% of all files.
4. `## Components`
   - One `### <module name>` per module (definition in rules.md). Each has these bullets: `Path`, `Responsibility`, `Depends on` (other modules it imports), `Used by`, `Key files` (≤ 5, cited).
   - Build module dependencies with `git grep -l -E` on each module's import path or alias. Never guess them.
5. `## Component Diagram`
   - One Mermaid `flowchart LR` block: one node per module and per external system in section 9, and one edge per `Depends on` or integration.
6. `## Entry Points`
   - Table `Entry | Kind | Location | Started by`.
   - Kind is one of: HTTP server, Worker, Scheduled job, CLI, Serverless handler, UI root, Library export, Script.
   - `Started by` is the exact command, cited.
7. `## Request and Data Flow`
   - A numbered list tracing the primary flow, from an entry point to storage or response and back. Each step is cited.
   - Name the flow in the first line. Choose the entry point of the most-referenced route, command or handler.
8. `## Data Storage`
   - Table `Store | Technology | Schema location | Migrations`.
9. `## External Integrations`
   - Table `System | Purpose | Client location | Config (env var names)`.
10. `## Configuration`
    - Config files, the loading order if visible, env var names (no values), and feature-flag mechanism. All cited.
11. `## Build, Run and Deploy`
    - Cited: the exact commands from manifest scripts, Makefile or Taskfile; CI pipelines with their trigger and jobs; container images, deployment targets and code generators.
12. `## Testing Layout`
    - Test locations, types (unit/integration/e2e), the runner command, fixtures and helpers locations. All cited.
13. `## Open Questions`

## Done when
- Every top-level directory has a Directory Map row.
- Every module has a Components entry and a diagram node.
- Every Entry Points row is confirmed.
