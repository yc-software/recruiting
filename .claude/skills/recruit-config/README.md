# recruit-config -- Shared Config

Skills contain **process**. This folder contains the **rules and data** they run on. Files ending in `.example` are templates. Run `/setup` and it writes the real copies for you by interviewing you (or copy them without the suffix and fill them in by hand). The copies are gitignored.

```
recruit-config/
├── playbook.md            <- shared operating rules (read first)
├── approval.md            <- draft-for-approval contract + reply grammar (s/d/e/x)
├── config-check.md        <- run by every skill first: is config real, or still a template? -> /setup
├── preflight.md           <- the check every draft passes
├── waas.md                <- WaaS as record + trigger, tool docs, gotchas
├── resolve-candidate.md   <- how to build one view of a candidate across systems
├── stages.md.example      -> stages.md   (WaaS stage -> next step + clocks)
├── gates.md.example       -> gates.md    (hard holds / flag-but-draft / not-a-gate)
├── voice.md.example       -> voice.md    (written by /voice-setup from your sent mail)
├── user.md.example        -> user.md     (you, loop schedule, scheduling prefs, Slack)
├── ashby.md.example       -> ashby.md    (optional -- only if you use Ashby)
├── people.md                             (created on first ok/hold -- per-person overrides)
├── CLAUDE.local.md                       (optional -- Slack bot token)
└── jobs/
    └── role.md.example    -> jobs/<role>.md (one per open role)
```

Run-time state (last run, handled messages, WaaS board snapshot, open drafts, numbered packages) lives in `recruit-state/` at the repo root, also gitignored.

## MCP servers

| Server | Purpose | Notes |
|--------|---------|-------|
| **WaaS** (`waas`) | Candidates, messages, notes, stages, jobs | `uv tool install git+https://github.com/yc-software/waas-mcp`, then `waas login`. |
| **Gmail / Calendar** | Read mail, create drafts, read/create events | Claude's built-in Google integrations. The HTML draft tool is required (see `playbook.md`). |
| **Ashby** (`ashby`, optional) | ATS mirror, interview schedules, feedback | [ryankicks/mcp-ashby](https://github.com/ryankicks/mcp-ashby). Install: `uv tool install git+https://github.com/ryankicks/mcp-ashby`. Needs `ASHBY_API_KEY`. |
| **Slack** (optional) | Deliver loop posts, read your replies | Your own bot token via `curl` (posts as the bot so you get notified). Token in `CLAUDE.local.md`. |

## Adding a role

Copy `jobs/role.md.example` to `jobs/<role>.md` and fill it in. Every skill reads `jobs/*.md` at run time.

## Handing the toolkit to someone else

They run `/setup`, which writes their own `user.md`, `stages.md`, `gates.md`, `voice.md` and roles. No skill file changes.

## Security

- Tokens only in `CLAUDE.local.md` (gitignored).
- No candidate data is stored in config. `recruit-state/` holds IDs and timestamps only, plus draft text for held packages; it is gitignored.
