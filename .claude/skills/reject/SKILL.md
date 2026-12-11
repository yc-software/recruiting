---
name: reject
description: |
  Draft a rejection with tone scaled to how far the candidate got, plus the archive step, held
  for approval. Use when the user says "reject X", "pass on X", "not moving forward with X", or
  any variation of a one-sided no.
allowed-tools:
  - Bash
  - Read
  - Write
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__claude_ai_Gmail__gmail_create_draft
  - mcp__gmail-drafts__gmail_send_draft
  - mcp__gmail-drafts__gmail_list_drafts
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

# Reject -- one-sided decision

**Read first:** `recruit-config/config-check.md` (if it fails, offer `/setup` before anything else), `playbook.md`, `approval.md`, `preflight.md`, `waas.md`, `resolve-candidate.md`; your `user.md`, `voice.md`, `gates.md`, `jobs/*.md`; `ashby.md` if used.

Use when **you** decided not to proceed. Mutual partings (timing, location, both agreed) and "took another offer" are `/reply` -- rejection language is wrong there.

## Procedure

1. **Context.** Resolve the candidate (`resolve-candidate.md`): WaaS stage, notes, messages; Gmail thread (threadId) and what you last said; calendar for who they met; Ashby stage/feedback if used. Work out how far they got, who they met, and what they did.
2. **Tone ladder.**

   | How far they got | Shape |
   |---|---|
   | Never spoke (applied / in review) | 2-3 sentences: thanks for the interest, not moving forward. |
   | First call | Short and gracious; thank them for the call. |
   | Technical round | Thank them for the exercise and name who they met; offer help if genuine. |
   | Final round / multiple rounds | Warm; acknowledge the time they put in; one specific, true detail; concrete help if you mean it. |

   Never explain what they did wrong. "Not moving forward" is enough.
3. **Draft** in your voice (`voice.md` rejection skeleton). Run `preflight.md`.
4. **Package** (`approval.md` §1) with the draft, channel, and the archive step:

   ```
   1. Jane Doe -- Interview (technical, met <interviewer>) -- reject
      Draft (Gmail, in thread "<subject>"): ...
      On send: archive in WaaS (reason: <reason>), WaaS note, Ashby archive if used
   ```
5. **Wait.** `d 1` creates the Gmail draft only (no archive). `s 1` (live session only) sends, then archives in WaaS, writes the WaaS note, mirrors to Ashby, archives the Gmail thread -- and verifies each. `e 1 ...` edits; `x 1` drops it.

## Channel

| Situation | Channel |
|---|---|
| Existing Gmail thread | Reply in thread |
| No thread, has WaaS short_id | WaaS message -- held in the package until `s N` (no WaaS drafts) |
| Never contacted, no thread | Archive only; no email unless you ask for one |

## Rules

1. Never send or archive without `s N` in a live session.
2. Archiving is part of the package, never a side effect of dismissing (`x`/👎) an item.
3. Personalize from the record only -- no invented details.
4. Reply in the existing thread; check for email-address changes first.
