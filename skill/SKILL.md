---
name: rescue-remotes
description: Find stuck, dead, or usage-limited Claude remote-control sessions and recover them. Diagnoses zombie processes, locates session history and uncommitted work in worktrees, extracts context, and launches fresh remotes with injected context. Use when remotes are unresponsive, hit usage limits, or can't be reconnected from desktop/mobile.
user_invocable: true
---

# Rescue Remotes

Find and recover stuck Claude remote-control sessions.

## Procedure

When this skill is invoked, execute ALL of the following steps automatically:

### Step 1 — Find zombie remote-control processes

```bash
ps aux | grep "remote-control" | grep -v grep
```

Parse each line for the `--name` and PID. If none found, tell the user there are no stuck remotes.

### Step 2 — Find their working directories

For each PID:

```bash
lsof -p <PID> 2>/dev/null | grep cwd
```

### Step 3 — Check for uncommitted work in worktrees

For each repo directory:

```bash
cd <repo_dir> && git worktree list
```

For any worktrees with `claude/*` branches:

```bash
cd <worktree_path> && git status --short && git log --oneline main..HEAD
```

Report what work exists (committed and uncommitted).

### Step 4 — Check for persisted plans on disk

```bash
find <repo_dir>/openspec -type f -mtime -3 2>/dev/null
```

Report any plans that were persisted before the session died.

### Step 5 — Kill zombie processes

```bash
kill <PID1> <PID2> ...
```

Verify dead:

```bash
ps aux | grep "remote-control" | grep -v grep
```

### Step 6 — Output ready-to-paste commands

For EACH dead remote, output a `rescue-remote` command. This script extracts conversation context from the old session, writes it to `.claude/previous-session.md` in the repo, adds a CLAUDE.md directive to read it on startup, and launches a new remote-control **always using `--spawn worktree --capacity 1`** to give each session an isolated git worktree (matching the standard setup).

**IMPORTANT:** The script `exec`s into `claude remote-control`, so it must be run by the USER in their own terminal — one terminal per remote.

### Final Output

After completing steps 1-5, output ready-to-paste commands:

```
Run each command in a separate terminal:

Terminal 1:
rescue-remote "<repo-dir-1>" "<name-1>"

Terminal 2:
rescue-remote "<repo-dir-2>" "<name-2>"
```

Each command launches: `claude remote-control --spawn worktree --capacity 1 --name "<name>"`

## How rescue-remote works

1. Finds the most recent session JSONL for the repo under `~/.claude/projects/`
   - Path encoding: repo absolute path with all non-alphanumeric chars replaced by `-`, prefixed with `-`
2. Extracts meaningful conversation content (user messages, assistant plans/decisions, file writes/edits) into `.claude/previous-session.md`
3. Adds a rule to the project CLAUDE.md telling the new agent to read `.claude/previous-session.md` on startup and continue from where the previous session left off
4. Launches `claude remote-control --spawn worktree --capacity 1 --name "<name>"` — worktree mode always, giving each on-demand session an isolated git worktree

## Key Facts

- Session JSONL lives at `~/.claude/projects/<encoded-path>/<session-uuid>.jsonl`
- Subagent sessions are in a `subagents/` subdirectory next to the parent JSONL
- Plans written to `<repo>/openspec/changes/` (or similar) survive session death — they're regular files on disk
- `lsof -p <PID> | grep cwd` finds a process's working directory on macOS
- `claude remote-control` does NOT support `--resume` — context injection via files is the only recovery path
