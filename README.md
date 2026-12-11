# Recruiting Co-Pilot

A recruiting assistant for founders, built as [Claude Code](https://claude.ai/code) skills. It runs on [Work at a Startup](https://www.workatastartup.com) (WaaS), Gmail and Google Calendar, with optional Slack delivery and optional [Ashby](https://ashbyhq.com).

## Why this exists

Recruiting is one of the hardest things you do as a founder. The only way to get good at it is to genuinely connect with people -- understand their motivations and skills, and be honest with yourself about whether it's a fit.

This toolkit takes the operational work off your plate so your time goes to judgment and conversations. It does **not** replace your judgment: you still find the people, interview them and convince them to join. And it is not for spamming candidates, on WaaS or anywhere else -- that doesn't work, and it wastes your time.

## How it works: three loops

Most recruiting tools wait for you to ask. This one comes to you with the work already done.

1. **Morning check-in** -- every morning, one post that leads with **Needs you today**: numbered items, each with the reason, any holds, and the draft email ready. You answer by number: `s 1, 3` (send), `d 2` (put it in Gmail drafts), `x 4` (drop).
2. **Hourly ping** -- by default every hour in your working hours, it checks Gmail and the latest messages in conversations you're already in, plus moves on your WaaS board, and drafts whatever's next. When nothing is new, it says nothing.
3. **Drafts waiting for your OK** -- every email is pre-drafted in your voice and held. **Nothing is ever sent without your explicit `s`** -- not by a scheduled run, not by a Slack reply, not by an emoji.

Three ideas hold it together:

- **WaaS is the record and the trigger.** Move a candidate on your WaaS board and the next step is prepared for you (you decide what each stage means in `stages.md`). Every action is written back as a dated WaaS note, so nothing is done twice.
- **Your rules.** You write your own holds in `gates.md` -- what should stop a draft outright, what should be flagged but still drafted, what isn't a concern. Every draft runs a pre-flight check against them, and against the record (no invented facts, right thread, slots actually free).
- **Your voice.** `/voice-setup` reads your own sent candidate emails and writes `voice.md`. When you edit a draft, it offers to learn the edit.

## A morning check-in looks like this

```
Recruiting check-in -- Tue Mar 3

Needs you today (3)
1. Jane Doe -- Screen -- offered Tue 10-12, waiting 2d
   Draft: "Tuesday at 10:30 works -- I'll send an invite..." (Gmail draft ready)
2. Sam Lee -- In Review (you moved him yesterday) -- first contact
   Flag: needs visa sponsorship (your gates.md)
   Draft: "Hi Sam -- saw you built ..."      alt hook: 2 b
3. Stale draft to Alex R -- already booked Thursday. x 3 to delete

Waiting on interviewer feedback (1)
- Chris P (interview Mon) -- chase note ready (d 4)

Waiting on them (2)
- Morgan T -- Reached Out 4d (nudge due tomorrow)

Done for you: drafted 2, recorded 3 WaaS notes
Reply: s 1 / d 2 / x 3 / e 2 <change> / ok <name>: <reason> / hold <name>: <reason>, revisit <date>
Checked: WaaS (2 jobs, 23), Gmail in/sent/drafts (14d), Calendar -- Skipped: none
```

## Skills

| Skill | What it does | Invoke with |
| --- | --- | --- |
| `/morning-checkin` | The daily post: Needs you today, feedback to chase, waiting on them, Done for you | scheduled; "check-in" |
| `/ping` | Hourly check of Gmail, your conversations and WaaS stage moves; silent when nothing's new | scheduled; "anything new?" |
| `/voice-setup` | Learns your voice from your sent mail | "learn my voice" |
| `/recruit` | Router | "recruit", "go" |
| `/triage` | The morning check-in, on demand | "triage", "what needs me" |
| `/pipeline` | Full pipeline by stage, with urgency tiers | "pipeline", "show me everyone" |
| `/review-applicants` | New inbound applicants, tiered against your bar | "who applied?" |
| `/outreach` | First contact with someone new | "reach out to X" |
| `/reply` | Any reply in an existing conversation | "reply to X" |
| `/reject` | A one-sided no, with the archive step | "pass on X" |
| `/schedule` | Open time, and lining up calls | "when am I free?" |
| `/candidate-status` | One person across every system | "where is X?" |
| `/candidate-brief` | One-paragraph background | "who is X?" |
| `/inbox-archive` | Suggests recruiting mail that's safe to archive | "clean up inbox" |
| `/open-profiles` | Opens a list of profile URLs | "open these" |

## Setup

### 1. Install Claude Code and clone

```bash
# https://claude.ai/code
git clone https://github.com/yc-software/recruiting.git
cd recruiting
```

Claude Code discovers every skill in `.claude/skills/` when you run `claude` from the repo root.

### 2. Install MCP servers

```bash
# WaaS
uv tool install git+https://github.com/yc-software/waas-mcp
waas login

# Ashby (optional)
uv tool install git+https://github.com/ryankicks/mcp-ashby
```

Gmail and Calendar use Claude's built-in Google integrations (you'll be asked to authorize on first use).

Create `.mcp.json` in the repo root:

```json
{
  "mcpServers": {
    "waas": { "type": "stdio", "command": "waas", "args": [], "env": {} },
    "ashby": { "type": "stdio", "command": "ashby", "args": [], "env": { "ASHBY_API_KEY": "your-ashby-api-key" } }
  }
}
```

Drop the `ashby` entry if you don't use Ashby. To upgrade the WaaS server later: `uv tool install git+https://github.com/yc-software/waas-mcp --force`, then restart Claude Code.

### 3. Your config

```bash
cd .claude/skills/recruit-config
cp user.md.example user.md          # you, loop schedule, scheduling preferences
cp stages.md.example stages.md      # what each WaaS stage triggers, and the clocks
cp gates.md.example gates.md        # your holds (ships empty -- fill in your own)
cp jobs/role.md.example jobs/<your-role>.md   # one per open role
cp ashby.md.example ashby.md        # only if you use Ashby
```

Then in Claude Code run `/voice-setup` to write `voice.md` from your sent mail. All of these are gitignored. See `.claude/skills/recruit-config/README.md` for what each file does.

### 4. Slack (optional)

To get the check-in and pings in Slack instead of the terminal: create a Slack app with a bot token (`chat:write`, `channels:history`), invite it to a channel, put the token in `.claude/skills/recruit-config/CLAUDE.local.md`, fill in the Slack section of `user.md`, and set `deliver_to: slack`.

### 5. Run the loops unattended

`/loop` inside Claude Code stops when the session closes, so schedule the loops with your OS. `scripts/recruit-loop.sh` runs one loop headless (`claude -p`) with every send, archive and stage-move tool disabled.

**cron** (`crontab -e`; adjust the path and times to your `user.md`):

```
0 8 * * 1-5      /path/to/recruiting/scripts/recruit-loop.sh morning-checkin
5 9-18 * * 1-5   /path/to/recruiting/scripts/recruit-loop.sh ping
```

**launchd (macOS):** create `~/Library/LaunchAgents/com.recruiting.ping.plist` with `ProgramArguments` = `[/path/to/recruiting/scripts/recruit-loop.sh, ping]` and a `StartCalendarInterval` per hour, then `launchctl load` it. Same for `morning-checkin`.

Logs go to `recruit-state/logs/`. Run state (last run, handled messages, WaaS snapshot, open drafts) lives in `recruit-state/` (gitignored), so restarts never re-post old items.

Your machine must be awake for cron/launchd to fire. A hosted scheduler that can run Claude Code works the same way.

### 6. Answer from wherever you are

- **In Claude Code** (`claude`, then `/triage` or reply to the check-in): `s N` sends.
- **In Slack:** `d`, `e`, `x`, `ask`, `ok`, `hold` work directly. `s N` is answered with "send it from Gmail, or `s N` in a live session" -- a scheduled run never sends.
- **In Gmail:** with `auto_gmail_drafts: true`, stage-triggered drafts are already in Gmail; hitting Send yourself is an approval too.

## Repo structure

```
.claude/skills/
├── morning-checkin/      <- daily check-in (scheduled)
├── ping/                 <- hourly check (scheduled)
├── voice-setup/          <- learns your voice
├── recruit/              <- router + global rules
├── triage/  pipeline/  review-applicants/
├── outreach/  reply/  reject/  schedule/
├── candidate-status/  candidate-brief/  inbox-archive/  open-profiles/
└── recruit-config/       <- rules and your config (see its README)
scripts/recruit-loop.sh   <- headless runner for the loops
recruit-state/            <- run state (gitignored, created on first run)
```

## Requirements

- [Claude Code](https://claude.ai/code)
- A [Work at a Startup](https://www.workatastartup.com) company account
- Google Workspace (Gmail + Calendar)
- [uv](https://docs.astral.sh/uv/) for installing MCP servers
- Optional: Ashby with API access; a Slack workspace with a bot
