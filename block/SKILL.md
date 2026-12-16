---
name: block
description: Opens or closes a scoped block of conversation with its own temporary memory. Inside a block, everything from outside is visible; once the block ends, nothing said inside it is used again.
argument-hint: "[start|end]"
arguments: [action]
disable-model-invocation: true
allowed-tools:
  - Bash(mv */.mem/*)
  - Bash(mv /tmp/claude-block/*)
  - Read(**/.mem/*/**)
  - Write(**/.mem/*/**)
  - Edit(**/.mem/*/**)
  - Read(//tmp/claude-block/**)
  - Write(//tmp/claude-block/**)
  - Edit(//tmp/claude-block/**)
metadata:
  state-dir: ./.mem/<session id> if ./.mem exists, else /tmp/claude-block/<session id>
  state-file: variables (depth, i)
---

# Block

`session-dir` is the path printed below. It is chosen this way:
- If the current directory has a `.mem/` folder: `.mem/<session id>`.
- Otherwise: `/tmp/claude-block/<session id>`.

The `variables` file holds two values:
- `depth`: the number of blocks currently open.
- `i`: the number of blocks ever opened in this session.

This state was read just before you saw this skill. The directory and the file are created if they are missing. Always use the printed `session-dir`; never pick a location yourself.

```!
if [ -d .mem ]; then d="$(pwd)/.mem/${CLAUDE_SESSION_ID}"; else d="/tmp/claude-block/${CLAUDE_SESSION_ID}"; fi
mkdir -p "$d"
[ -f "$d/variables" ] || printf 'depth=0\ni=0\n' > "$d/variables"
echo "session-dir: $d"
echo "variables:"; cat "$d/variables"
open=$(ls "$d" | grep -E '^[0-9]+\.mem$' | sort -n | tail -n 1)
echo "latest open block file: ${open:-none}"
```

## Action: `$action`

- **`start`**
  1. Create `session-dir/<i>.mem` and write the block's opening context to it.
  2. Increment both `i` and `depth`, and save both to `variables`.
- **`end`**
  1. If `depth` is 0, reply exactly `No open block.` and stop.
  2. Take the latest open block file shown above.
  3. From now on, disregard every point in it.
  4. Rename it from `<n>.mem` to `<n>.closed.mem`.
  5. Decrement `depth` and save it to `variables`.
- **Anything else, including empty**
  - Ask with the question tool, with the text exactly `No start or end mentioned. Please choose one.` and the options `start` and `end`.
  - Then follow the chosen action.

## While a block is open (depth > 0)

- After each reply, append a one-line summary of new facts and decisions to the latest open `.mem` file in `session-dir`.
- Don't write anything to persistent memory.
