---
name: triage
description: |
  The morning check-in, on demand. Same sources, same procedure and same output as
  /morning-checkin: "Needs you today" with drafts ready in numbered packages, then feedback to
  chase, who you're waiting on, and a Checked/Skipped line. Use when the user says "triage",
  "what needs me", "what's going on", "start of day", or any variation.
allowed-tools:
  - Bash
  - Read
  - Write
  - Edit
  - Skill
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__google-workspace__calendar_get_events
  - mcp__claude_ai_Gmail__gmail_create_draft
  - mcp__gmail-drafts__gmail_list_drafts
  - mcp__gmail-drafts__gmail_send_draft
  - mcp__waas__health_check
  - mcp__waas__job_list
  - mcp__waas__pipeline_show
  - mcp__waas__applicant_list
  - mcp__waas__candidate_batch
  - mcp__waas__candidate_status_show
  - mcp__waas__candidate_status_update
  - mcp__waas__candidate_messages_list
  - mcp__waas__candidate_message_send
  - mcp__waas__candidate_notes_list
  - mcp__waas__candidate_note_create
  - mcp__ashby__application_list
  - mcp__ashby__application_info
  - mcp__ashby__application_feedback_list
  - mcp__ashby__interview_schedule_list
---

# Triage -- the morning check-in, on demand

Run `recruit-config/config-check.md` first (if it fails, offer `/setup` before anything else). Then run the procedure in `.claude/skills/morning-checkin/SKILL.md` (steps 1-5) and present its output. Same packages, same numbering, same reply grammar. Drafts come **in** the packages -- don't stop at counts and ask which category to open.

Because this is a live session, replies are handled here (`approval.md` §4): `s N` sends and records, `d N` drafts, `x N` drops, and so on.

## Extras when run on demand

- If `/morning-checkin` or `/ping` already ran today, mark what's new since then with `(new)`.
- After the Needs you section, add one line for **New applicants not yet reviewed: N** (WaaS `applicant_list(needs_response: true, compact: true)`; Ashby application-review stage if used). Don't list them -- offer `/review-applicants`.
- If the user asks for the inbox view, add **Archivable** with a count and offer `/inbox-archive`.

## Inbox classification checks (keep these)

1. **Any email from a personal address is checked against WaaS (and Ashby if used) before it's called noise.** Active candidates' mail can look casual ("Catch up?", "Thanks for having me").
2. **Check every open job**, not just one role; a person may be active on another.
3. **Silently double-check anything conversational you put in noise** (Re: threads, back-and-forth). If in doubt, move it out of noise. Don't show this work.
4. Your noise senders are in `user.md`; skip them without checks.

## Gate -- don't present until every source has been checked

WaaS (health check, every watched job's board, notes for active candidates), Gmail inbox/sent/drafts (14 days), calendar (with `responseStatus`), Ashby feedback for anyone past a first interview (if used), `recruit-state/`. End with the `Checked: ... -- Skipped: ...` line.
