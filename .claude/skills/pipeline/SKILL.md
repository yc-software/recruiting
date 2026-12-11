---
name: pipeline
description: |
  Show the full recruiting pipeline with priority actions at the top. Leads with 🔴/🟡 urgency
  tiers (clocks from stages.md), then the full roster by WaaS stage. Cross-references WaaS,
  Gmail, Calendar, Drafts and Ashby (if used). Use when the user asks "pipeline", "show me
  everyone", "full status", or wants a complete view.
allowed-tools:
  - Bash
  - Read
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__google-workspace__calendar_get_events
  - mcp__gmail-drafts__gmail_list_drafts
  - mcp__waas__health_check
  - mcp__waas__job_list
  - mcp__waas__pipeline_show
  - mcp__waas__applicant_list
  - mcp__waas__candidate_batch
  - mcp__waas__candidate_notes_list
  - mcp__ashby__job_list
  - mcp__ashby__application_list
  - mcp__ashby__application_info
  - mcp__ashby__application_feedback_list
  - mcp__ashby__interview_schedule_list
---

# Pipeline

**Read first:** `recruit-config/config-check.md` (if it fails, offer `/setup` before anything else), `playbook.md`, `preflight.md`, `waas.md`, `resolve-candidate.md`; your `user.md`, `stages.md`, `jobs/*.md`; `ashby.md` if used.

Read-only. To act on anything here, reply with its number and the skill builds a package (`approval.md`).

## Procedure

### 1. Gather every active candidate

1. **WaaS (the record):** `health_check`, `job_list`, then `pipeline_show(job_id)` for each watched job (from `jobs/*.md`, or every open job). Don't hardcode job IDs.
2. **Ashby (if used):** `job_list`, then `application_list(status: "Active")` for each open job.
3. **Gmail (21 days):** threads with people in scope -- anyone in a WaaS stage, plus intro threads (`subject:(intro OR introduction)`) and your own outreach. Catches people not yet in WaaS.
4. Deduplicate by email, then name.

### 2. Check each candidate (gate)

For every candidate you'll show: WaaS stage + notes; Gmail inbox and sent (14d, by email **and** name); drafts; calendar (4 weeks, `responseStatus`); Ashby stage and feedback (if used, for anyone past a first interview). If you skipped any, go back. Start the output with the Checked line.

### 3. Present

```
## Pipeline (as of {date})
Checked: WaaS ({N} across {N} jobs), Gmail in/sent (14-21d), Drafts, Calendar (4 wks), Ashby ({N}) -- Skipped: none

### 🔴 Act now
| # | Candidate | Background | Stage | Waiting since | Next step |

### 🟡 Reply or decide
| # | Candidate | Background | Stage | Waiting since | Next step |

### Full pipeline by WaaS stage (latest stage first)
#### Offer / Interview / Screen / Reached Out / In Review
| # | Candidate | Job | In stage since | Last exchange | Status |
```

**Tier rules (clocks from `stages.md`):**
- 🔴: they replied and you haven't, past the reply clock; invite not accepted and the call is within 48h; a question blocking scheduling; a post-interview decision overdue.
- 🟡: needs scheduling; needs a decision; a nudge or close-out clock has run out; the stage's next step (from `stages.md`) hasn't been done per WaaS notes.
- Exclude from tiers: accepted and upcoming; ball in their court; archived.

Order within a tier: longest waiting, then later stage first. Show everyone in the full pipeline, including struck-through archived people for completeness.
