---
name: inbox-archive
description: |
  Suggest inbox emails that are "complete" and safe to archive. Shows the list for
  the hiring manager to review and confirm before archiving anything. Use when the user asks "clean up
  my inbox", "archive noise", "what can I archive", or "clear out the junk".
allowed-tools:
  - Bash
  - Read
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__google-workspace__gmail_archive
  - mcp__google-workspace__gmail_bulk_archive
---

**Read first:** `recruit-config/config-check.md` (if it fails, offer `/setup` before anything else), `playbook.md`; your `user.md` (noise senders). Archiving happens only after your explicit OK in a live session; scheduled runs never archive.

# Inbox Archive

Suggest emails that are safe to archive, then wait for the hiring manager to confirm.

## Procedure

### Step 1: Pull inbox

```
gmail_query_emails(user_id: "<hiring manager email from user.md>", query: "in:inbox newer_than:14d", max_results: 50)
```

### Step 2: Classify each email as archivable or not

An email is **safe to archive** if it matches ANY of these:

#### Definitely archive (noise)
- Senders on your noise list in `user.md`
- Ashby stage change notifications ("[Ashby] Candidate X has changed stage")
- Ashby feedback reminders ("[Ashby] Reminder: Please Submit Your Feedback")
- Calendar accepts/declines from room resources
- Marketing emails (CATEGORY_PROMOTIONS)
- Self-emails (from hiring manager to hiring manager)
- Event invites already answered or in the past

#### Probably archive (completed)
- Candidate emails where the hiring manager already replied AND no follow-up needed
  - Scheduling confirmed + calendar invite sent
  - Rejection sent
  - Question answered
- Vendor emails that are informational (e.g. a sourcing vendor's daily update)
- Contracts that are countersigned and done
- Ashby application notifications for candidates auto-archived by bot

#### DO NOT archive
- Any email where the candidate is waiting for the hiring manager's reply
- Unread emails from candidates
- Emails requiring a decision (feedback to review, questions to answer)
- Emails from colleagues that need a response

### Step 3: Present the suggestion — DO NOT ARCHIVE YET

```
## Inbox Archive Suggestion

### Safe to archive (noise) — {count} emails
| # | From | Subject | Why |
|---|------|---------|-----|
| 1 | Code review bot | 5 review notifications | Already merged |
| 2 | Ashby | Candidate Z applied + archived | Bot handled |
| 3 | SaaS vendor | Terms of Service update | Marketing |
| 4 | Job board | 7,866 new jobs | Digest |
| ... | | | |

### Probably safe (completed) — {count} emails
| # | From | Subject | Why |
|---|------|---------|-----|
| 1 | Vendor contact | Agreement countersigned | Done — contract signed |
| 2 | Sourcing vendor | Monday update: no new candidates | Informational |
| ... | | | |

### Keeping (needs action) — {count} emails
| # | From | Subject | Why keeping |
|---|------|---------|------------|
| 1 | Candidate M | Post-onsite questions | Needs reply |
| 2 | Candidate K | Asking for update | Needs decision |
| ... | | | |

**Archive all {N} "safe" emails?** Or review the "probably safe" list too?
```

### Step 4: Wait for confirmation

**DO NOT call `gmail_archive` or `gmail_bulk_archive` until the hiring manager confirms.**

The hiring manager may:
- "yes" → archive all "safe to archive" emails
- "yes, and the probably safe ones too" → archive both tiers
- "remove #3 from the list" → exclude specific emails
- "skip" → don't archive anything

### Step 5: Execute (only after approval)

1. Collect all approved message IDs
2. Use `gmail_bulk_archive(message_ids)` for efficiency
3. Report: "Archived {N} emails."

## Rules

1. **NEVER archive without explicit approval.** Suggest first, always.
2. **When in doubt, keep it.** If you're not sure whether an email is done, put it in "Keeping."
3. **Never archive unread candidate emails.** Even if they look like noise, an unread email from a candidate deserves review.
4. **Show what you're keeping and why.** The hiring manager should see both what you'd archive AND what you'd keep, so they can catch mistakes.
5. **Group by tier.** "Safe" vs "Probably safe" vs "Keeping" — let the hiring manager decide how aggressive to be.
