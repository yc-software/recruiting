---
name: schedule
description: |
  Find open time on the hiring manager's calendar and line up candidate calls. Two modes:
  "when am I free?" (availability) and "schedule my calls" (match candidates to slots and
  prepare the emails and invites as packages). Use when the user says "schedule", "when am I
  free", "find me time", "line up candidates", or any variation.
allowed-tools:
  - Bash
  - Read
  - Write
  - Skill
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__google-workspace__calendar_get_events
  - mcp__google-workspace__calendar_create_event
  - mcp__google-workspace__calendar_list
  - mcp__claude_ai_Gmail__gmail_create_draft
  - mcp__gmail-drafts__gmail_send_draft
  - mcp__gmail-drafts__gmail_list_drafts
  - mcp__waas__candidate_show
  - mcp__waas__candidate_status_show
  - mcp__waas__candidate_status_update
  - mcp__waas__candidate_notes_list
  - mcp__waas__candidate_note_create
  - mcp__ashby__candidate_search
  - mcp__ashby__application_info
  - mcp__ashby__interview_schedule_create
  - mcp__ashby__interview_schedule_list
  - mcp__ashby__lookup
---

# Schedule

**Read first:** `recruit-config/config-check.md` (if it fails, offer `/setup` before anything else), `playbook.md`, `approval.md`, `preflight.md`, `waas.md`; your `user.md` (timezone, bookable hours, call lengths, buffer, invite title, video link, interviewers), `stages.md`, `voice.md`, `jobs/*.md`; `ashby.md` if used.

Your scheduling habits are **yours**: everything below that sounds like a preference (hours, lengths, buffers, titles) comes from `user.md`. If a value isn't set, ask once and offer to save it.

## Part 1: Find open time

1. Pull calendar events for the range (`calendar_get_events`, your timezone).
2. For each weekday, find gaps inside your bookable hours that fit the call length for the round (`jobs/<role>.md` -> Rounds), respecting your buffer. Note all-day events and anything you've marked as blocked.
3. Present:

   ```
   | Day | Open | Fits |
   |-----|------|------|
   | Mon 3/23 | 1:45-4:00pm | 4 first calls or 2 technical |
   ```

   Compute every day-of-week; don't guess. If the user only asked "when am I free", stop here.

## Part 2: Match candidates to slots

1. **Who needs scheduling:** candidates who offered times, confirmed a time with no invite yet, need a reschedule, or just moved to a stage whose `stages.md` step is scheduling.
2. **Match** each to a real open slot -- soonest first, honoring times they offered. Never offer one slot to two people, including slots already offered in open drafts (`recruit-state/open-drafts.json`, Gmail drafts).
3. **Later rounds:** CC the interviewer(s) `user.md` lists for that round. If more than one could run it, ask which. Check their calendars too.
4. **Build packages** (`approval.md` §1): the email draft (propose or confirm, from `voice.md`), the invite (only for a time the candidate already confirmed), the WaaS stage/note. Run `preflight.md`.

## Executing (live `s N` only)

1. **Email:** send the draft in the existing thread.
2. **Invite** (confirmed times only): title and video link/address from `user.md`; candidate + you (+ interviewer) as attendees. For tentative holds, create with notifications off and say so in the package.
3. **WaaS:** move the stage if it changed (`state` + `pipeline_stage`, see `waas.md`) and write a dated note.
4. **Ashby (if used):** make sure the candidate has an application on the job; create the interview schedule (`interview_schedule_create`). Ashby does not create calendar events -- step 2 is separate.
5. **Verify** each: event exists with the right attendees, email in Sent, WaaS stage/note reads back, Ashby schedule listed.

## Rules

1. Never create an invite before the candidate confirms the time.
2. Never send without `s N` in a live session.
3. Flag ambiguous dates ("Thursday" -- which?) instead of guessing.
4. Check threads for times the candidate already rejected and for email-address changes.
5. Report invite status honestly: `accepted` = confirmed; `needsAction` = invite sent, not yet accepted.
