# Agent instructions -- Recruiting Co-Pilot

This repo is a recruiting assistant for founders. Its skills live in `.claude/skills/<name>/SKILL.md`; each one is a plain-markdown procedure any agent can follow (in Claude Code they're slash commands like `/setup`, `/triage`). Shared rules and the founder's own config are in `.claude/skills/recruit-config/` (start with its `README.md`).

## Setup comes first

The skills run on config files only the founder can fill in (`user.md`, `jobs/<role>.md`, `stages.md`, `gates.md`, `voice.md`, optional Slack and Ashby). They ship as `.example` templates and the real copies are gitignored, so a fresh clone has none of them.

1. **First session in this repo** -- before anything else, run the config check (`.claude/skills/recruit-config/config-check.md`). If anything is missing or still template-only, tell the founder in one line and offer to run `/setup` (`.claude/skills/setup/SKILL.md`). It interviews them, writes every file itself, and connects WaaS, Gmail/Calendar and optional Slack/Ashby. Don't tell them to copy and edit the `.example` files by hand.
2. **Any skill, any time** -- if the config it needs is missing or template-only, stop and start `/setup` first (it only asks about the gaps), then return to what was asked. Never fill a gap with a guess, and never draft from template values.
3. **Scheduled runs** (`scripts/recruit-loop.sh`) can't interview anyone: they post one "setup incomplete -- run /setup" line (at most daily) and exit. See `config-check.md`.

`/setup` is safe to re-run: it shows what's already set and asks only about what's missing or what the founder wants to change.

## Hard rules (from `recruit-config/approval.md`)

- **Nothing is sent without the founder's explicit `s N`** in a live session. Scheduled runs read, draft, record and post; they never send, archive, move a stage or delete a draft.
- **WaaS is the record and the trigger.** Every action gets a dated WaaS note, read back to verify. Read notes and open drafts before proposing anything.
- **Every draft passes `recruit-config/preflight.md`** (holds, already-done, facts traceable to the record, real slots, voice).
- **Secrets** only in `recruit-config/CLAUDE.local.md` or `.mcp.json` (both gitignored). No candidate data in config or git.

## Tool names

Skills name tools the way Claude Code exposes MCP servers (`mcp__waas__job_list`, `mcp__ashby__...`, Gmail/Calendar tools). In another agent, use the equivalent tool from the same server (WaaS MCP, Gmail, Google Calendar, optional Ashby MCP and Slack bot via `curl`). If an equivalent doesn't exist, say which step you can't do rather than working around it.
