---
name: ping
description: |
  The periodic check (default hourly in working hours). Checks Gmail and the latest messages in
  conversations the hiring manager is already in, plus WaaS stage moves; prepares a draft
  package for anything new; stays silent when nothing is new. State is kept in a file, so a
  restart never re-posts old items. Replaces the old recruit-watch. Use on its schedule, or when
  the user says "ping", "anything new?", "check now".
allowed-tools:
  - Bash
  - Read
  - Write
  - Edit
  - Grep
  - Glob
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__google-workspace__calendar_get_events
  - mcp__claude_ai_Gmail__gmail_search_messages
  - mcp__claude_ai_Gmail__gmail_read_message
  - mcp__claude_ai_Gmail__gmail_create_draft
  - mcp__gmail-drafts__gmail_list_drafts
  - mcp__waas__health_check
  - mcp__waas__job_list
  - mcp__waas__pipeline_show
  - mcp__waas__candidate_show
  - mcp__waas__candidate_status_show
  - mcp__waas__candidate_messages_list
  - mcp__waas__candidate_notes_list
  - mcp__waas__candidate_note_create
  - mcp__ashby__application_info
  - mcp__ashby__interview_schedule_list
  - mcp__ashby__application_feedback_list
---

# Ping -- the hourly check

**Read first:** `recruit-config/config-check.md` (if it fails, offer `/setup` before anything else), `playbook.md`, `approval.md`, `preflight.md`, `waas.md`, `resolve-candidate.md`; your `user.md`, `stages.md`, `gates.md`, `people.md` (if present), `voice.md`, `jobs/*.md`; `ashby.md` if you use Ashby.

**Never sends, archives, moves a stage, or deletes a draft** (`approval.md` §2). It reads, drafts, records, and posts.

## Cadence

`ping_every` (default `60m`) inside `working_hours`; `weekend_ping_every` on weekends (default off). Outside those hours, exit immediately. Scheduling is done outside Claude Code -- see `scripts/recruit-loop.sh`.

## Scope -- only conversations you're in

- people you reached out to, introduced, or were introduced to;
- candidates in any active WaaS stage (Reached Out onward, and In Review once you've moved them there);
- any candidate whose WaaS stage changed since the last run.

Out of scope: cold inbound you haven't engaged, new-applicant alerts, sourcing digests, platform reminders and marketing. Those wait for `/review-applicants`.

## State file: `recruit-state/ping-state.json`

```json
{
  "last_run": "2026-03-03T17:00:00Z",
  "handled_message_ids": ["gmail:18e...", "waas:abc123:9876"],
  "waas_board": { "<job_id>": { "<short_id>": { "stage": "Screen", "entered_at": "..." } } },
  "pending": { "<candidate key>": { "package": 2, "posted_at": "...", "last_seen_message": "gmail:18e..." } }
}
```

Create it (and `recruit-state/`) on first run. On the first run, snapshot the board and record current message IDs **without posting** -- you're establishing a baseline, not announcing history. Write the file at the end of every run, even a silent one.

## Procedure

### 1. Gather what's new since `last_run`

1. **Gmail:** inbox messages newer than `last_run` from or about people in scope (search by their email addresses; include threads you're on with intros). Skip IDs in `handled_message_ids`.
2. **Latest messages on your conversations:** for each in-scope candidate with a WaaS `short_id`, the newest `candidate_messages_list` entry; new if its ID isn't handled. (WaaS direct messages don't always produce Gmail notifications.)
3. **WaaS stage moves:** `pipeline_show` for each watched job; diff against `waas_board`. Every changed or new `(short_id, stage)` is an event.
4. **Calendar:** candidate events in the next 48 hours whose `responseStatus` is still `needsAction` -> flag once.

### 2. Before posting anything, check it isn't already handled

For each event: is there already a booking on the calendar, a reply you sent (Sent, by email **and** name), a Gmail draft, or a WaaS note recording the step? If so, mark it handled and move on. Pending items already posted are **not reposted** unless something new arrived for that person.

### 3. Prepare packages

- New reply from a candidate -> reply package (scheduling, question, decline, etc.).
- Stage move -> the step from `stages.md` for the new stage, including the intake gut check for In Review.
- Run `preflight.md` A and B on every draft. Hard hold -> one-line ask, no draft.
- If `auto_gmail_drafts: true` and the item is stage-triggered, create the Gmail draft, add it to `recruit-state/open-drafts.json`, and write a WaaS note (`<date> -- drafted <step> (Gmail draft)`).
- Number the packages and append them to `recruit-state/packages.json`.

### 4. Post -- or stay silent

If there are no new packages and no new flags, post nothing. Print one console line (`[11:00] ping: nothing new`) and save state.

Otherwise, post once (format as in `/morning-checkin`, "Needs you" section only), ending with the reply line and `_Checked: ..._`.

**Slack delivery** (when `deliver_to: slack`): post with your bot token so you get a notification (a Slack MCP would post as you). Token from `CLAUDE.local.md`, channel and IDs from `user.md`:

```bash
jq -n --arg c "$CHANNEL_ID" --arg t "$TEXT" '{channel:$c, text:$t}' | \
curl -s -X POST https://slack.com/api/chat.postMessage \
  -H "Authorization: Bearer $BOT_TOKEN" \
  -H "Content-Type: application/json; charset=utf-8" -d @-
```

End the message with `cc <@YOUR_USER_ID>`.

### 5. Read replies from Slack (if used)

At the start of each run, read the bot's recent threads (`conversations.history` / `conversations.replies`, form-encoded, same token). Read the actual messages -- never infer from `reply_count`. Apply `approval.md` §4:

- `d N`, `e N ...`, `ask N`, `x N`, `ok ...`, `hold ...` -> do it, confirm in the thread, write the WaaS note.
- `s N` -> do **not** send. Reply: "Draft N is in Gmail -- send it there, or `s N` in a live session." Create the Gmail draft if it doesn't exist yet. WaaS-only items: "held for a live session".
- 👍 = `d N`; 👎 = `x N` (dismiss only -- never archive).

### 6. Save state

Update `last_run`, `handled_message_ids` (keep the last 30 days), `waas_board`, `pending`.

## Rules

1. Silent when nothing is new. No "all clear".
2. Never repost a pending item unless something new arrived for that person.
3. Check sources fresh every run; never treat an old post as truth.
4. Never send, archive, move stages, or delete drafts.
