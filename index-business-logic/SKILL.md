---
name: index-business-logic
description: Writes `.mem/business-logic.md` (domain summary, glossary, entities, workflows, business rules, state machines, roles, calculations, background jobs, domain events) for the codebase indexer. Invoked by the `index` skill; use directly only to regenerate that one file.
---

# index-business-logic -> `.mem/business-logic.md`

Before starting, read `../index/rules.md` (relative to this file) and obey it. If `.mem/.inventory.txt` is missing, run `bash ../index/scripts/inventory.sh "$REPO_ROOT" > "$REPO_ROOT/.mem/.inventory.txt"`. Write ONLY `.mem/business-logic.md`. "Business logic" has the meaning given in rules.md; never describe plumbing.

**Read:**
- every file in `SCHEMAS_MIGRATIONS_API_CONTRACTS` except migrations
- for migrations: the earliest one and the 5 most recent, in full; list only the names of the rest
- the files in `DOMAIN_CANDIDATE_PATHS` whose directory name is `models`, `entities`, `entity`, `domain` or `aggregates`, in full, at most 40, largest first
- the per-module samples from the reading budget

**Searches** (each regex is run with `git grep -n -E`, opening ±30 lines around each match):
- Rules: `throw|raise|Err\(|errors\.New|fail\(|abort\(|ValidationError|InvalidArgument|assert` restricted to domain, service and use-case paths.
- State: `status|state|stage|phase` near `enum|case|switch|match|transition|==`.
- Authorization: `role|permission|policy|can[A-Z]|authorize|isAdmin|scope|guard`.
- Money and calculations: `price|amount|total|tax|discount|fee|rate|balance|score|quota|limit`.
- Background work: `cron|schedule|@Scheduled|setInterval|celery|sidekiq|bull|queue|worker|job`.
- Events: `emit|publish|dispatch|on[A-Z]\w*Event|EventEmitter|subscribe|listener|outbox`.

## Output: `# Business Logic`, then these sections, verbatim and in order
1. `## Domain Summary`
   - 3-6 cited sentences: the problem domain, its users/actors, and the core value the system provides.
2. `## Glossary`
   - Table `Term | Meaning in this codebase | Defined at`.
   - Include every entity, plus every domain term used in ≥ 3 files.
3. `## Domain Entities`
   - One `### <Entity>` per entity, with these bullets, all cited:
     - `Defined at`
     - `Key fields` (identity, status, foreign keys, money/quantity fields; ≤ 10)
     - `Relationships` (`<Entity> <1-1|1-N|N-N> <Entity>`)
     - `Lifecycle`
     - `Persisted in`
4. `## Core Workflows`
   - One `### <Workflow name>` per user- or system-initiated use case, ranked by the number of routes, commands or handlers involved, at most 15.
   - Each has these bullets: `Trigger` (route, command, event or schedule), `Steps` (numbered and cited), `Outcome`, `Side effects` (writes, emails, external calls, events).
5. `## Business Rules and Invariants`
   - Table `Rule (plain English) | Type | Enforced at`.
   - Type is one of: Validation, Authorization, Calculation, State transition, Uniqueness, Limit/Quota, Referential.
6. `## State Machines`
   - One `### <Entity>.<field>` each, with the states, then a Mermaid `stateDiagram-v2` block, then the transition sites (cited).
7. `## Roles and Permissions`
   - Table `Role | Can | Enforced at`.
8. `## Calculations and Algorithms`
   - One bullet per non-trivial formula: its inputs, its output, rounding/currency handling, and where it lives (cited).
9. `## Background and Scheduled Processes`
   - Table `Process | Schedule or trigger | What it does | Location`.
10. `## Domain Events`
    - Table `Event | Emitted at | Handled at`.
11. `## Open Questions`
    - Include every rule whose intent cannot be read from the code.

## Done when
- Every entity appears in both Glossary and Domain Entities.
- Every Rules row cites the exact enforcing line.
- No section describes framework plumbing.
