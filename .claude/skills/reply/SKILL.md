---
name: reply
description: |
  Reply to a candidate in an existing conversation: scheduling, advancing, questions,
  prequalifying, mutual partings, congrats, close-outs and everything in between. Reads the full
  situation, drafts in your voice, and holds it as a package for approval. Use when the user says
  "reply to X", "draft for X", "write back to X", or "email X" when a thread exists.
allowed-tools:
  - Bash
  - Read
  - Write
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__google-workspace__gmail_bulk_get_emails
  - mcp__google-workspace__calendar_get_events
  - mcp__claude_ai_Gmail__gmail_create_draft
  - mcp__gmail-drafts__gmail_send_draft
  - mcp__gmail-drafts__gmail_list_drafts
  - mcp__gmail-drafts__gmail_delete_draft
  - mcp__google-workspace__gmail_archive
  - mcp__waas__candidate_show
  - mcp__waas__candidate_status_show
  - mcp__waas__candidate_status_update
  - mcp__waas__candidate_messages_list
  - mcp__waas__candidate_message_send
  - mcp__waas__candidate_notes_list
  - mcp__waas__candidate_note_create
  - mcp__ashby__candidate_search
  - mcp__ashby__application_info
  - mcp__ashby__application_change_stage
  - mcp__ashby__archive_reason_list
---

# Reply to a candidate

**Read first:** `recruit-config/config-check.md` (if it fails, offer `/setup` before anything else), `playbook.md`, `approval.md`, `preflight.md`, `waas.md`, `resolve-candidate.md`; your `user.md`, `stages.md`, `gates.md`, `people.md` (if present), `voice.md`, `jobs/<role>.md`; `ashby.md` if used.

One-sided "we're not moving forward" -> `/reject`. Everything else is here.

## Procedure

1. **Context** (in parallel): WaaS stage, notes and messages; the Gmail thread (threadId) and the latest exchange; your sent mail to them; drafts; calendar; Ashby if used. And -- most important -- anything the user just told you (call notes, instructions, tone). User context beats templates.
2. **Situation.** Pick the situation and its skeleton from `voice.md`:

   | Situation | What the draft must do |
   |---|---|
   | They offered times | Pick a real free slot (`/schedule` logic); confirm it; say an invite is coming |
   | They confirmed a time | Confirm; invite goes in the package |
   | Need to propose times | 2-3 real open slots with timezone |
   | You missed/dropped something | Own it plainly (only if the record shows it), offer new times |
   | Advance to next round | One specific line from the call; what the next round is (from `jobs/<role>.md` -> Rounds); time options; CC the interviewer from `user.md` |
   | **Prequalify** (promising but unclear) | Ask about the specific gap (e.g. "what have you built end to end recently?"); offer no meeting time |
   | Question | Answer from `jobs/<role>.md` -> Standard answers; flag anything new, legal or visa-complex for you |
   | Competing offers | Move fast: soonest real slots; ask them to tell you if timelines shift |
   | Mutual parting | "As we discussed..." -- no rejection language |
   | Took another offer | Genuine congrats; door open |
   | Withdrew / timing / location | Gracious; door open |
   | Re-engaging after a gap | Warm, no guilt, one new reason to talk |
3. **Holds and pre-flight.** Run `preflight.md` A and B.
4. **Package** (`approval.md` §1), including any WaaS stage move or archive the reply implies. Only include an archive when the conversation is clearly closing.
5. **Wait** for the reply grammar. On `s N` (live only): send in thread -> invite if confirmed -> WaaS stage/note -> Ashby mirror -> archive the Gmail thread only if closing out. Verify each.

## Channel

| Situation | Channel |
|---|---|
| Existing Gmail thread | Reply in thread (`threadId`) |
| No thread, has WaaS short_id | WaaS message (held in the package until `s N`) |
| Replying to a WaaS notification email | Use the `@inbound` reply address (see `waas.md`), never the notification sender |

## Rules

1. Never create a Gmail draft, send or archive without the matching reply (`d`/`s`) -- and never send outside a live session.
2. Personalize from the record and the user's context; never invent history.
3. Reply in the existing thread; check for email-address changes first.
4. Read the room: mutual parting is not a rejection; another offer is a congrats.
5. When unsure of tone, ask.
