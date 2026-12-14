---
name: block
description: Use when I say /block start or /block end. This is a block of conversation. Any and all conversation that happens within a start and end of this block assumes its own memory which is preserved and any information from outside is imported. The block has its own scope where it can access information from outside but the outside can't access the information from inside.
---

# Args Required

- count: 1
- possible values: [start, end]
- fallback: Ask using question tool, and mention exactly "No start or end mentioned. Please choose one."

## Variables used in this skill

- `session`: current session, set by the timestamp of the first invocation
- `i`: count starting with 0, that gets incremented on each use.
- `depth`: integer variable for counting a stack, starts at 0. Keeps track of open blocks and depth
- `session-dir`: requires `session`. Expand to path /tmp/`session`
- `variables-file`: requires `session` and `session-dir`. Expand to path `session-dir`/variables

## On Invocation

- Check if `session` is set, reuse it and read `variables-file`. Or else:
  - set `session` to the current timestamp
  - Create new `session-dir`
  - Create new `variables-file`, that keeps track of the current value of `i` and `depth` as:
  ```
      depth=0
      i=0
  ```

## While a block is open (depth > 0)

- After each reply, append a one-line summary of new facts and decisions to the latest open `.mem` file in `session-dir`
- Don't write anything to persistent memory

## Start

- Create {`session-dir`/`i`.mem} and write the block's opening context to it
- Increment both `i` and `depth`, update both in `variables-file`

## End

- If `depth` is 0, say "No open block." and stop
- Take the highest-numbered `.mem` file in `session-dir` not ending in `.closed.mem`
- From now on, disregard every point in it
- Rename it from `n.mem` to `n.closed.mem`
- Reduce `depth` by one, save to `variables-file`
