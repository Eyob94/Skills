---
name: add-rust-dep
description: Add dependencies to the current Rust project
---

This skill adds depndencies to the current crate

# Syntax

- `{{string}}` - string variable
- `{[array]}` - array variable
- `> x` save input to `x`
- `(...)`, single choice options like enums
- `[...]`, multi choice options like a vector
- `<...|{{condition}}>`, optional, use if condition is true
- `{\..\}`, evaluated between `\` and use output in place

## 1. Questions

1. **Default List**: ( yes, no ) > {{default}}
2. **Additional dependency**: > {[deps]}


## 2. Implementation

1. if {\{{default}} == 'yes' \}, append to {[deps]}
    - tokio, features = full
    - serde, features = derive
    - serde_json
    - strum, features = derive
    - thiserror
    - tracing
    - uuid, features = v4, serde
    - tracing-subscriber
    - chrono, features = serde
    - axum, features = macros
    

2. for {{dep}} in {[deps]}, `cargo add {{dep}}`, along with its features
