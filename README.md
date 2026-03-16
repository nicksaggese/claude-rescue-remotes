# rescue-remotes

Recover dead Claude Code remote-control sessions without losing context.

When a remote hits a usage limit or crashes, `claude remote-control` doesn't support `--resume`. This tool extracts the conversation context from the dead session and injects it into a fresh remote so it picks up where the last one left off.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/nicksaggese/claude-rescue-remotes/main/install.sh | bash
```

Or manually:

```bash
# Copy the script
cp bin/rescue-remote ~/.claude/scripts/rescue-remote
chmod +x ~/.claude/scripts/rescue-remote

# Copy the skill
mkdir -p ~/.claude/skills/rescue-remotes
cp skill/SKILL.md ~/.claude/skills/rescue-remotes/SKILL.md

# Add to PATH
echo 'export PATH="$HOME/.claude/scripts:$PATH"' >> ~/.zshrc
```

## Usage

### From a terminal (recover a specific remote)

```bash
rescue-remote "/path/to/your/repo" "my session name"
```

This will:

1. Find the most recent dead session for that repo
2. Extract the conversation (plans, decisions, file edits) into `.claude/previous-session.md`
3. Add a `CLAUDE.md` directive so the new agent reads it on startup
4. Launch a fresh `claude remote-control` that continues the work

### From Claude Code (diagnose all stuck remotes)

```
/rescue-remotes
```

This will scan for zombie `remote-control` processes, check for uncommitted work, kill them, and give you ready-to-paste `rescue-remote` commands.

## How it works

Claude Code stores session history as JSONL files under `~/.claude/projects/`. The path encoding replaces all non-alphanumeric characters with `-`:

```
/Users/you/dev/my-app → -Users-you-dev-my-app
```

`rescue-remote` finds the most recent `.jsonl` for your repo, extracts the meaningful parts (user messages, assistant plans, file writes), and writes them to `.claude/previous-session.md` in your repo. It then adds a rule to your project's `CLAUDE.md`:

> **Given** a new session is starting in this project,
> **when** `.claude/previous-session.md` exists,
> **then** read it first to understand the prior conversation, decisions made, and work completed — then continue from where it left off.

The new remote-control session reads `CLAUDE.md` on startup, discovers the context file, and continues the work.

## Requirements

- Claude Code CLI (`claude`)
- Python 3 (for JSONL parsing)
- macOS or Linux

## What gets extracted

| Content | Included | Why |
|---------|----------|-----|
| User messages (>20 chars) | Yes | Captures intent and instructions |
| Assistant responses (>200 chars) | Yes | Captures plans, decisions, summaries |
| File write/edit paths | Yes | Shows what was changed |
| Tool call details | No | Too noisy, not useful for context |
| System messages | No | Internal, not relevant |
| Short messages | No | Usually acknowledgments |

## License

MIT
