---
name: outreach
description: |
  First contact with a candidate you haven't emailed before: background, a specific hook, real
  time options, drafted in your voice and held for approval. Use when the user says "reach out
  to X", "email X" (no prior contact), or when a candidate lands in WaaS "In Review".
allowed-tools:
  - Bash
  - Read
  - Write
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__google-workspace__calendar_get_events
  - mcp__claude_ai_Gmail__gmail_create_draft
  - mcp__gmail-drafts__gmail_send_draft
  - mcp__gmail-drafts__gmail_list_drafts
  - mcp__waas__candidate_show
  - mcp__waas__candidate_status_show
  - mcp__waas__candidate_status_update
  - mcp__waas__candidate_messages_list
  - mcp__waas__candidate_message_send
  - mcp__waas__candidate_notes_list
  - mcp__waas__candidate_note_create
  - mcp__ashby__candidate_search
  - mcp__ashby__candidate_info
  - mcp__ashby__application_change_stage
---

# Outreach -- first contact

**Read first:** `recruit-config/config-check.md` (if it fails, offer `/setup` before anything else), `playbook.md`, `approval.md`, `preflight.md`, `waas.md`, `resolve-candidate.md`; your `user.md`, `stages.md`, `gates.md`, `people.md` (if present), `voice.md`, `jobs/<role>.md`; `ashby.md` if used.

## Procedure

1. **Is this really first contact?** Classify the person (`resolve-candidate.md` Step 0). Search Gmail sent by their email **and** name, and read their WaaS messages and notes. If there's any prior exchange or they messaged/applied, this is a `/reply`, not outreach.
2. **Holds.** Run `preflight.md` A against `gates.md` and `people.md`. Hard hold -> one-line ask, stop. Flag -> carry it into the package.
3. **Intake gut check** (`stages.md`): one line if they miss your bar in `jobs/<role>.md`. Still draft unless it's a hard hold.
4. **Background.** WaaS profile (positions, education, links); Ashby if used; their own site/GitHub if linked.
5. **Hook.** One true, specific sentence about them, connected to something real in `jobs/<role>.md` -> The pitch. Offer an alternate hook as `N b`.
6. **Time.** Offer 2 real open slots from your calendar (`/schedule` Part 1 logic), not already offered to anyone else. Or, if your `voice.md` says you prefer "open to a chat?", skip times.
7. **Draft** in your voice using the first-outreach skeleton in `voice.md`, with facts only from `jobs/<role>.md`. Run `preflight.md` B.
8. **Package:**

   ```
   1. Sam Lee -- In Review -> first contact (WaaS message | Gmail new thread)
      Background: <one line>
      Flag: <from gates.md, or none>
      Hook a: "Saw you built ..."   (1 b for: "...")
      Draft: ...
      On send: WaaS -> Reached Out, dated note; Ashby -> Reached Out if used
   ```
9. **Wait** for the reply grammar (`approval.md` §4). On `s 1` (live only): send, move WaaS to Reached Out (`state` + `pipeline_stage`), write the note, mirror to Ashby, verify.

## Channel

| Situation | Channel |
|---|---|
| Has a WaaS short_id, no email thread | WaaS message (held in the package until `s N`; no WaaS drafts) |
| Not in WaaS (intro, referral, found elsewhere) | Gmail, new thread |
| Any existing email thread | Not outreach -> `/reply` |

## Writing rules (on top of `voice.md`)

- One specific, verifiable hook. No superlatives about the candidate ("perfect fit", "exactly what we need").
- Pitch only facts from `jobs/<role>.md`. Never invent perks, numbers or names.
- The ask goes on its own line.
- Batch outreach: stagger offered times; never send the same template verbatim twice.

## Follow-ups

Nudge and close-out timing comes from `stages.md` (Reached Out clocks). Each nudge adds one new reason to talk, not "just following up". The loops draft these automatically when the clock runs out.

## Profile red flags (mention in the package, don't decide)

Broken or near-empty profile links, contact details that don't match the claimed location, duplicate applications with identical details.
