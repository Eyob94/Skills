---
name: index-patterns
description: Writes `.mem/patterns.md` (architectural and design patterns, conventions for naming, errors, logging, validation, data access, DI, async, state, APIs, tests, security, how-to recipes, inconsistencies) for the codebase indexer. Invoked by the `index` skill; use directly only to regenerate that one file.
---

# index-patterns -> `.mem/patterns.md`

Before starting, read `../index/rules.md` (relative to this file) and obey it. If `.mem/.inventory.txt` is missing, run `bash ../index/scripts/inventory.sh "$REPO_ROOT" > "$REPO_ROOT/.mem/.inventory.txt"`. Write ONLY `.mem/patterns.md`. A pattern needs ≥ 3 distinct files, or a mandate in docs or lint config (rules.md). Count files with `git grep -l -E '<regex>' | wc -l`.

**Read:**
- the per-module samples from the reading budget
- lint configs from `TOOLCHAIN_AND_LANGUAGE_CONFIG`
- `CONTRIBUTING*`, `CLAUDE.md`, `AGENTS.md`, `.cursorrules`, and docs whose headings mention conventions or style

**Searches** (one per section; extend each regex with the matching vocabulary of the frameworks in `.mem/frameworks.md`):
- Error Handling: `class \w+(Error|Exception)|Result<|errors\.(New|Wrap|Is)|try \{|except |rescue |catch \(|\?;`
- Logging and Observability: `logger\.|log\.(info|warn|error|debug)|console\.(log|error)|tracing::|span|metrics?\.|otel|sentry`
- Validation: `zod|yup|joi|pydantic|BaseModel|class-validator|@Valid|validator|serde\(|schema\.parse`
- Data Access: `Repository|repo\.|\.query\(|\.execute\(|session\.|prisma\.|knex|sqlx|gorm|ActiveRecord|DbContext`
- Dependency Injection and Wiring: `@Injectable|@Inject|Depends\(|container\.|provide\(|wire\.|new \w+Service\(`
- Async and Concurrency: `async |await |Promise\.all|goroutine|go func|tokio::|spawn|Mutex|channel|ThreadPool|asyncio\.`
- State Management: `createSlice|useReducer|create\(\(set|zustand|redux|pinia|signal\(|observable|Store\b`
- API Conventions: `@(Get|Post|Put|Delete|Patch)|router\.(get|post)|app\.(get|post)|APIRouter|HandleFunc|Route\(`
- Security Patterns: `auth|jwt|bcrypt|argon|csrf|cors|helmet|sanitize|escape|rateLimit|permission`
- Testing Patterns: no regex; use the inventory's `TEST_FILES` plus 3 sampled tests.

## Pattern entry format (used in every pattern section)
`### <Pattern name>`, then exactly these bullets:
- `Description`: one sentence.
- `Occurrences`: `<n> files`, followed by up to 5 cited paths.
- `Canonical example`: `path:start-end`. It must not be generated code, and it is the clearest instance you read.
- `Rule to follow`: one imperative sentence, for example: "Throw `DomainError` subclasses from services; never return null for a missing entity."

## Output: `# Patterns`, then these sections, verbatim and in order
1. `## Summary`
   - Table `Pattern | Section | Files`, sorted by Files descending.
2. The pattern sections, each using the entry format:
   - `## Architectural Patterns`
   - `## Design Patterns` (Repository, Factory, Strategy, Adapter, Observer, Builder, Singleton, Middleware/Chain, Decorator, Command, Unit of Work, ...)
   - `## Code Organization and Naming` (file, directory, class, function, constant, test naming; barrel files; import aliasing and ordering)
   - `## Error Handling`
   - `## Logging and Observability`
   - `## Validation`
   - `## Data Access`
   - `## Dependency Injection and Wiring`
   - `## Async and Concurrency`
   - `## State Management`
   - `## API Conventions` (paths, versioning, response envelope, pagination, status codes, error shape)
   - `## Testing Patterns` (structure, naming, fixtures/factories, mocking approach, assertion style)
   - `## Security Patterns`
3. `## How-To Recipes`
   - 3 to 6 recipes, one `### How to add <a new X>` each, for the most frequent kinds of unit in the repo (endpoint, model, page, command, job, test, ...).
   - Each recipe is numbered steps naming the exact files to create or edit, modeled on a cited existing example.
4. `## Inconsistencies`
   - Table `Concern | Variant A (files) | Variant B (files) | Dominant`, for concerns handled in two or more competing ways.
5. `## Open Questions`

## Done when
Every pattern meets the ≥ 3 files rule, every recipe step names a real file, and Summary counts equal the Occurrences counts.
