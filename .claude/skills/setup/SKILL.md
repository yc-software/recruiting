---
name: setup
description: |
  First-run and repair setup for the recruiting toolkit. Interviews the hiring manager and writes
  every config file itself -- roles, WaaS stages and clocks, holds, voice, loop times, Slack/Gmail/
  WaaS/Ashby connections, user.md -- then shows how to schedule the loops unattended. Safe to
  re-run: shows what's already set and only asks about gaps. Use when the user says "setup",
  "get started", "configure", "onboard me", on the first session in this repo, or whenever
  recruit-config/config-check.md finds missing or template-only config.
allowed-tools:
  - Bash
  - Read
  - Write
  - Edit
  - Glob
  - Grep
  - Skill
  - mcp__waas__health_check
  - mcp__waas__job_list
  - mcp__waas__pipeline_show
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__calendar_list
  - mcp__google-workspace__calendar_get_events
  - mcp__claude_ai_Gmail__gmail_search_messages
  - mcp__gmail-drafts__gmail_list_drafts
  - mcp__ashby__job_list
  - mcp__ashby__archive_reason_list
  - mcp__ashby__lookup
---

# Setup

Gets a founder from a fresh clone to a working morning check-in and hourly ping. You do the writing; the founder answers questions. Every config file under `recruit-config/` is gitignored, so nothing they tell you leaves their machine through git.

**Read first:** `recruit-config/README.md`, `recruit-config/config-check.md`, and every `.example` file in `recruit-config/` (they are the shape of what you write). Then read whatever real config already exists.

## Principles

- **Re-runnable.** Start with a status table; only ask about gaps. Never overwrite a value the founder already set unless they ask to change it. Keep `voice.md` "Learned rules" and `people.md` untouched.
- **Look it up before asking.** Pull what you can from the tools (name and email from the Gmail profile, timezone from the calendar, jobs and stage names from WaaS, Ashby IDs from Ashby). Ask the founder to confirm, not to type.
- **Few questions at a time.** One section per turn, 2-4 questions, each with your proposed default. "Enter" (or "ok") accepts the defaults.
- **Write as you go.** Save each section as soon as it's answered, so a session that ends halfway keeps its progress. Show the diff or the filled table after each write.
- **Secrets stay local.** Tokens and API keys go only in `CLAUDE.local.md` or `.mcp.json` (both gitignored). Never echo a token back in full.
- **No sending, ever.** Setup reads mail and calendars to learn; it never sends, archives, or moves anything.

## Procedure

### 0. Status

Run `recruit-config/config-check.md` and show the result as a table:

| Item | File | Status |
|---|---|---|
| You, timezone, company | `user.md` | set / template / missing |
| Roles | `jobs/*.md` | 2 roles / none |
| Stages and clocks | `stages.md` | ... |
| Holds | `gates.md` | ... |
| Voice | `voice.md` | ... |
| Loop times | `user.md` -> Loops | ... |
| WaaS | MCP | connected / not connected |
| Gmail + Calendar | MCP | ... |
| Slack (optional) | `user.md` + `CLAUDE.local.md` | ... / skipped |
| Ashby (optional) | `.mcp.json` + `ashby.md` | ... / skipped |
| Loops scheduled | crontab / launchd | yes / no |

If everything is set: say so, offer to change any one item, and stop. Otherwise work through the gaps in the order below (connections first -- later steps read from them). The founder can say "skip" to any optional item and come back later with `/setup`.

### 1. Connections

1. **WaaS.** Call `health_check`. If it fails, walk them through: `uv tool install git+https://github.com/yc-software/waas-mcp`, `waas login`, and the `waas` entry in `.mcp.json` (create `.mcp.json` from the README snippet if absent). Claude Code must be restarted to load a new MCP server -- say so, and tell them to run `/setup` again afterwards; it picks up where it left off.
2. **Gmail + Calendar.** Run one harmless read (`in:sent newer_than:7d`, max 1; today's calendar events). If either fails, ask them to authorize the Google integration in their agent, then retry. Confirm a draft-listing tool is available (`playbook.md` needs the HTML draft tool); if not, say which features will be limited.
3. **Slack (optional).** Ask: "Check-in and pings in the terminal, or in Slack?" If Slack:
   - They create a Slack app with a bot token (`chat:write`, `channels:history`) and invite the bot to a channel. Give the steps; don't do it for them.
   - Ask them to paste the bot token; write it to `.claude/skills/recruit-config/CLAUDE.local.md` as `SLACK_BOT_TOKEN=...`.
   - Verify with `auth.test` (gives the bot user ID) and `conversations.info` on the channel they name (gives the channel ID and confirms the bot is a member). Ask for their own Slack user ID (profile -> "Copy member ID").
   - Post one test message ("Recruiting setup: test post") and ask them to confirm they got a notification.
   - Fill the Slack section of `user.md` and set `deliver_to: slack`.
4. **Ashby (optional).** Ask whether they use Ashby. If yes: install `uv tool install git+https://github.com/ryankicks/mcp-ashby`, add the `ashby` entry with their `ASHBY_API_KEY` to `.mcp.json`, restart, then fill `ashby.md` from `ashby.md.example` using `archive_reason_list`, `lookup` and `job_list` to find source, archive-reason, job and stage IDs. Ask for their Ashby user ID and feedback form ID if the lookups can't find them. If no: leave `ashby.md` absent -- every skill treats a missing `ashby.md` as "no Ashby".

### 2. You (`user.md` -> Hiring Manager, Scheduling preferences, Interviewers, Noise senders)

Prefill from the tools, then confirm: name, first name, email, company, timezone (from the calendar), video link, office address and short name (or "remote"). Then scheduling preferences (first call length, later round length, bookable hours, buffer, invite title) -- propose the template defaults. Then interviewers: name, email and which round(s) each runs. Then noise senders: propose the two in the template plus any automated senders you see often in their recruiting mail.

### 3. Roles (`jobs/<role>.md`, one per role)

Call `job_list`. Show their open WaaS jobs and ask which ones they're hiring for now. For each, write `jobs/<slug>.md` from `role.md.example`:

- **Where it lives:** WaaS job ID from `job_list`, public posting URL (offer the WaaS job URL), Ashby job/stage IDs if Ashby is set up.
- **The pitch:** ask for 3-5 true, specific facts (what the company does, why this role now, team, comp/equity range if they share it, location/remote). Offer to draft them from the job description; they confirm.
- **The bar:** must-haves, strong signals, not-a-fit, exceptions. Ask "What would make you say no in the first 30 seconds of reading a profile?" and "What would make you break your own bar?"
- **Standard answers** and **Rounds:** remote, process, visa, timeline, AI-in-interviews policy; the rounds with length, format and interviewer (link back to the interviewers in `user.md`).

### 4. Stages and clocks (`stages.md`)

Read the stage names for their jobs from `job_list`. Start from `stages.md.example`:

- Map each real WaaS stage to a row; add rows for custom stages they use (ask what each one should prepare). Stage names must match WaaS exactly.
- Confirm the clocks one at a time with the defaults: nudge after **5** business days, close-out after **12**, feedback chase after **1** business day, stalled offer after **3** days, unaccepted invite flagged **48h** before.
- Keep the intake gut check and prequalify sections.

### 5. Holds (`gates.md`)

The buckets ship empty on purpose. Ask three questions and file each answer in its bucket, one rule per line:

1. "Who should I never draft to without asking you first?" -> **Hard hold**. (Prompts: declined recently, an interviewer vetoed them, companies you've agreed not to recruit from.)
2. "What should I draft anyway but flag?" -> **Flag but draft**. (Prompts: visa sponsorship, location, sourced rather than applied, recent unanswered contact.)
3. "What looks like a concern but isn't, for you?" -> **Not a gate**. (Prompts: warm intros, people who applied to another of your roles, founders whose company shut down.)

Remove the commented examples from a bucket once it has real rules. If they have nothing for a bucket, write `- (none yet)` so the file no longer reads as template-only.

### 6. Voice (`voice.md`)

If `voice.md` is missing or template-only, run `/voice-setup` (it reads their own sent candidate mail and shows sample drafts). If it exists, show the Shape section and ask whether to keep it or re-run.

### 7. Loops (`user.md` -> Loops)

Ask, with defaults:

- Morning check-in time (`morning_checkin_at`, default `08:00` weekdays, or `off`).
- Ping cadence (`ping_every`, default `60m`) and the hours it runs (`working_hours`, default `08:00-19:00 Mon-Fri`); weekend pings (`weekend_ping_every`, default `off`).
- Where posts go (`deliver_to`: `terminal` or `slack`, from step 1).
- `auto_gmail_drafts` (default `false`): explain it in one line -- stage-triggered drafts land in Gmail up front so they can review and hit Send from their phone; the assistant still never sends.
- Weekly funnel day (default `Monday`), `graduate_after` (default `off`), `never_graduate` (default `outreach, rejection`).

### 8. Schedule the loops unattended

`/loop` inside a session stops when the session closes, so the loops need an OS scheduler (or any hosted scheduler that can run the agent headless). Generate the exact entries from `user.md`, using the absolute repo path (`pwd`) and their timezone:

- **cron:** one `morning-checkin` line at `morning_checkin_at` on weekdays, and one `ping` line per `ping_every` inside `working_hours` (offset the ping a few minutes from the check-in so they don't collide), plus a weekend ping line if `weekend_ping_every` is set. Example for the defaults:
  ```
  0 8 * * 1-5      /abs/path/recruiting/scripts/recruit-loop.sh morning-checkin
  5 9-18 * * 1-5   /abs/path/recruiting/scripts/recruit-loop.sh ping
  ```
  cron uses the machine's timezone; if that differs from `user.md`, convert the hours or add `CRON_TZ=` where supported, and say which you did.
- **launchd (macOS):** two plists in `~/Library/LaunchAgents/` (`ProgramArguments` = the script and the loop name; one `StartCalendarInterval` per run time).

Show the entries and ask before installing them. On "yes", install (`crontab -l` + append, or write the plists and `launchctl load`), then list them back to verify. Make sure `scripts/recruit-loop.sh` is executable. Remind them the machine must be awake for runs to fire. Offer one dry run now: `./scripts/recruit-loop.sh ping`, then show the tail of `recruit-state/logs/ping.log`.

### 9. Finish

Run `config-check.md` again and show the final status table. Then:

- one line on what happens next ("First check-in tomorrow at 08:00 in Slack; pings hourly 08:00-19:00 on weekdays");
- offer to run `/triage` now to see the first check-in;
- remind them `/setup` is safe to re-run any time (new role, new interviewer, changed clocks).

## Rules

1. Never ask for something you can look up; confirm it instead.
2. Never overwrite a set value without asking. Re-runs only fill gaps unless asked to change something.
3. Secrets only in `CLAUDE.local.md` / `.mcp.json`. Never in `user.md`, never in git, never printed in full.
4. Don't invent pitch facts, bar rules or holds. Propose from their own job descriptions and mail; they confirm.
5. Never send, archive, move stages or delete drafts -- setup only reads and writes local config (and, with their OK, their scheduler).
