---
name: morning-checkin
description: |
  The scheduled daily check-in. Re-queries every source and posts one update that leads with
  "Needs you today": numbered packages with drafts ready, answered s/d/x by number. Then
  interviewer feedback to chase, people you're waiting on, an optional weekly funnel line, and
  a "Done for you" footer. Runs unattended (see scripts/recruit-loop.sh) or on demand. Use when
  the user says "morning check-in", "check-in", "what needs me today", or on the daily schedule.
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
  - mcp__waas__applicant_list
  - mcp__waas__candidate_show
  - mcp__waas__candidate_batch
  - mcp__waas__candidate_status_show
  - mcp__waas__candidate_messages_list
  - mcp__waas__candidate_notes_list
  - mcp__waas__candidate_note_create
  - mcp__ashby__job_list
  - mcp__ashby__application_list
  - mcp__ashby__application_info
  - mcp__ashby__application_feedback_list
  - mcp__ashby__interview_schedule_list
---

# Morning Check-in

One post a day, at `morning_checkin_at` from `user.md`, with the work already done. You read it, reply with numbers, and you're through your recruiting for the morning.

**Read first:** `recruit-config/config-check.md` (if it fails, offer `/setup` before anything else), `playbook.md`, `approval.md`, `preflight.md`, `waas.md`, `resolve-candidate.md`; your `user.md`, `stages.md`, `gates.md`, `people.md` (if present), `voice.md`, `jobs/*.md`; `ashby.md` if you use Ashby.

**This skill never sends, archives, moves a stage or deletes a draft** (`approval.md` §2). When run on a schedule those tools aren't even available. In a live session, your `s N` replies are handled after the post, per `approval.md`.

## Procedure

### 1. Gather (all sources, every time -- in parallel)

1. **WaaS:** `health_check`; `job_list`; `pipeline_show` for each watched job (from `jobs/*.md`, or all open jobs). For each candidate in an active stage: `candidate_status_show`, latest `candidate_messages_list` entry, `candidate_notes_list`.
2. **Gmail:** inbox and sent (last 14 days) for every candidate in scope (`playbook.md` -> Scope); search by email address **and** name. Drafts list.
3. **Calendar:** past 7 days and next 14 days; for candidate events, read attendee `responseStatus`.
4. **Ashby (if configured):** active applications per job; feedback for anyone past a first interview; interview schedules.
5. **State:** `recruit-state/open-drafts.json`, `recruit-state/ping-state.json` (to know what the hourly ping already prepared).

If a source fails, keep going and say so in the Checked line.

### 2. Decide what needs the hiring manager today

For each candidate in scope, work out who holds the ball and for how long, using the clocks in `stages.md`:

- They replied and you haven't -> a reply package.
- Their stage changed (vs. the snapshot) and the new stage's step hasn't been done (check WaaS notes) -> the step from `stages.md`.
- A clock in `stages.md` has run out (nudge, close-out, offer stalled) -> the matching package.
- An interview happened and there's no feedback -> a chase note to the interviewer (in **Waiting on interviewer feedback**, not in Needs you).
- Feedback is in and there's no decision -> a "your call" item with the feedback summary and both drafts (advance / decline) as `N a` / `N b`.

### 3. Build each package

For every item in **Needs you today**: run `preflight.md` A (holds, already-done, prior contact), draft in your voice from `voice.md` using the facts in `jobs/<role>.md`, run `preflight.md` B, and assemble the package (`approval.md` §1). If `auto_gmail_drafts: true` and the item is stage-triggered, create the Gmail draft now and record it in `recruit-state/open-drafts.json`, then write a WaaS note (`<date> -- drafted <step> (Gmail draft)`).

Reuse what the hourly ping already prepared (same package, same draft) instead of drafting twice.

### 4. Stale-draft sweep

For every entry in `open-drafts.json` and every Gmail draft addressed to a candidate: if the person has since been booked, archived, advanced past that step, or already got a sent reply, list it as `x N` ("stale draft -- delete?"). Never delete it yourself.

### 5. Post

```
*Recruiting check-in -- Tue Mar 3*

*Needs you today (4)*
1. Jane Doe -- Screen -- offered Tue 10-12, waiting 2d
   Draft: "Tuesday at 10:30 works -- I'll send an invite..." (Gmail draft ready)
   WaaS: note on send
2. Sam Lee -- In Review (moved yesterday) -- first contact
   Flag: profile not shared yet (gates.md)
   Draft: "Hi Sam -- saw you built ..."   alt hook: 2 b
3. Priya K -- Interview done Fri, feedback 2/2 Yes -- your call
   3 a: advance (draft ready)   3 b: decline (draft ready)
4. Stale draft to Alex R -- already booked Thu. x 4 to delete

*Waiting on interviewer feedback (1)*
- Chris P (Interview, Mon) -- chase to <interviewer>: "Any notes on Chris? ..." (d 5 to draft)

*Waiting on them (3)*
- Morgan T -- Reached Out 4d (nudge due tomorrow)
- ...

*Funnel (Mondays)* In Review 12 -> Reached Out 8 -> Screen 4 -> Interview 2 -> Offer 0 | last week: +6 reached out, 3 replies, 2 screens

*Done for you* drafted 3, chased 1 interviewer, recorded 4 WaaS notes

Reply: s 1, 3a / d 2 / x 4 / e 2 <change> / ok <name>: <reason> / hold <name>: <reason>, revisit <date>
_Checked: WaaS (3 jobs, 41), Gmail in/sent/drafts (14d), Calendar, Ashby -- Skipped: none_
```

- Number continuously across sections so every actionable line has one number.
- Save the numbered packages to `recruit-state/packages.json` (number -> candidate, step, channel, draft text or draft ID) so replies can be matched later, including from Slack.
- **Deliver** per `deliver_to` in `user.md`: print to the terminal, or post to Slack with the bot token (see the `/ping` skill for the curl call). Always also print to the console.
- If nothing needs you, still post a two-line check-in (Waiting on them + Checked). The morning check-in is the one post that's never silent.

### 6. Handle replies

Follow `approval.md` §4 exactly. In a live session, `s N` executes the package (send, then WaaS note, stage, invite if confirmed, Ashby mirror), and verifies each step. From Slack, `s N` gets the "send it from Gmail, or in a live session" answer.

## Running it every morning, unattended

`/loop` dies when the session closes, so schedule it outside Claude Code. See `scripts/recruit-loop.sh` and the README ("Run the loops unattended") for cron and launchd examples.
