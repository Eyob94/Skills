---
name: setup-rust-env
description: Setup a Rust environment. Use when asked to setup a rust environment in a new directory, or a directory that does not include rust.
---

# Other skills used

- `add-rust-dep`

# Syntax

- `{{string}}` - string variable
- `{[array]}` - array variable
- `> x` save input to `x`
- `(...)`, single choice options like enums
- `[...]`, multi choice options like a vector
- `<...|{{condition}}>`, optional, use if condition is true
- `{\..\}, ...`, whatever is between `\` is evaluated by YOU to decide whether to continue with the action specified after it.

This skill is to setup a rust project, ask the questions here first, before implementing anything.
This prevents half-baked projects in case user quits mid-way and saves the user time instead of waiting between steps

## 1. Questions (ask all at once, before running anything)

Use the AskUserQuestion tool. Ask ONE question per call and wait for the answer before asking the next.
Offer the options listed; never ask the user to tupe out answers to several questions at once

1. **Project Name**: > {{name}}
2. **Location**: ( New directory in `{{name}}`, current_directory ) > `location`
3. **Project Type**: ( monorepo, library, binary ) > {{type}}
4. **App Kind**: [ CLI, CRUD, Web, Desktop UI ] > {{kind}}
5. **config files**: [ rustfmt, clippy ] > {{configs}}

## 2. Create the project

### Libarary

```bash
cargo (new, init) --lib <--name|{{`location`=='current_directory'}}> {{name}}

```

### Binary

If it's a binary, do:

```bash
cargo (new, init) <--name|{\{{location}}=='current_directory'\}> {{name}}

```

### Monorepo

If it's a monorepo: do

1. ```bash
   cargo new {{name}} && cd {{name}}
   rm -rf src
   ```
2. Create a crates directory
   ```bash
   mkdir -p crates
   ```
3. Update `Cargo.toml` to:

   ```toml
   [workspace]
   resolver = "3"
   members = ["crates/*"]

   [workspace.dependencies]
   ```

4. Add a simple default crate with {{name}} as `{{name}}-core`

## 3. Dependencies

Read `add-rust-dep` skill for the dependencies and follow it.

1. `{{type}}` includes:

   - CLI
     - if this is chosen, add clap as a dependency with feature = derive
   - CRUD
     - if this is chosen, add sqlx with dependency with feature = chrono, uuid, postgres, runtime-tokio, macros, migrate, tls-rustls
   - Web
     - if this is chosen, ask to add Leptos and if so, add leptos
   - Desktop UI
     - if this is chosen, add egui and eframe

Execute `add-rust-dep`, for monorepos, dependencies should only be added to the root `Cargo.toml` or `[worskpace.dependencies]`, not crate level

## 4. Configs

1.  - For rustfmt.toml, add this:
      ```toml
      comment_width = 100
      format_code_in_doc_comments = true
      imports_granularity = "Crate"
      imports_layout = "Vertical"
      wrap_comments = true
      group_imports = "One"
      ```
    - clippy.toml, keep empty

## 5. Verification

3. Finally run to check everything is working, in order, and if any errors, report to the user:
   - cargo check
   - cargo clippy
   - cargo +nightly fmt --check
   - cargo build
