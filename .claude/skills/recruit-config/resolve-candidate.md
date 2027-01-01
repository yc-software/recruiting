# Unified Candidate Resolver

Shared procedure for building a complete candidate view from all sources.
Other skills should reference this file when they need to look up a candidate.

## Usage

When a skill needs to resolve a candidate (by name, short_id, or email), follow this procedure.
Run all sources in parallel where possible.

## Step 0: Classify the inbound (do this FIRST)

Before drafting any outreach, determine which of three categories the candidate is in. This decides whether the next message is a reply or cold outreach — and skipping this step is the most common way to misframe a draft.

Run in parallel:
1. `mcp__waas__candidate_messages_list(short_id)` — WAAS conversation
2. `mcp__waas__candidate_notes_list(short_id)` — WAAS notes (the record of what's been done)
3. `application_info(applicationId)` — Ashby application (if Ashby is configured and the ID is known)

Then label:

| Category               | Signal                                                                                                                 | Channel for outreach                          |
| ---------------------- | ---------------------------------------------------------------------------------------------------------------------- | --------------------------------------------- |
| **Applied**            | WaaS shows an application to your job, OR Ashby `appliedViaJobPostingId` / `submitterUserAgent` non-null, OR a WAAS "X applied for Y" email is in Gmail | Reply on the application thread               |
| **Direct-messaged you** | WAAS messages has any `from_candidate: true` entry, AND not Applied                                                    | Reply via `mcp__waas__candidate_message_send` |
| **Sourced** (pure)     | No candidate-initiated messages AND not Applied                                                                        | Cold outreach via WAAS message                |

**Important gotchas:**
- Ashby `sourceType: Sourced` is NOT the same as the "Sourced" category above. Ashby labels both pure-sourced AND WAAS-direct-message candidates as `sourceType: Sourced`. Only `candidate_messages_list` distinguishes them.
- Absence of a Gmail "X applied for Y" notification does NOT mean the candidate has not contacted you. WAAS direct-messages (candidate messages your company from its profile rather than Apply on a posting) do not generate Gmail notifications and do not set `appliedViaJobPostingId` — they will look like pure sourcing unless you check messages.
- Triage output that says `Applied: <job>` is descriptive, not authoritative — it can reflect a scoring/job-match inference, not a formal application event. Verify with `application_info` before treating the candidate as an applicant.

## Step 1: Identify the candidate

Start with whatever you have:
- **Name** → search Ashby + WAAS
- **short_id** → query WAAS API directly
- **Email** → search Ashby + Gmail

## Step 2: Query all sources

### WAAS Profile (if short_id known)
```
mcp__waas__candidate_show(short_id: "{short_id}")
```
Returns: name, email, role, experience, location, us_authorized, us_visa_sponsorship,
positions, educations, github_url, linkedin_url, profile_url.

### WAAS Status (if short_id known)
```
mcp__waas__candidate_status_show(short_id: "{short_id}")
```
Returns: state, state_changed_at, archive_reason, pipeline_stage, contacted_at, last_messaged_at.

### WAAS Messages (if short_id known)
```
mcp__waas__candidate_messages_list(short_id: "{short_id}")
```
Returns: conversation history with sender_name, from_candidate flag, message text, timestamps.

### Ashby (if configured)
```
candidate_search(name: "Candidate Name")
→ candidate_info(id: candidate_id)
→ application_info(applicationId: app_id)
```
Returns: Ashby stage, application status, interview schedule, source, custom fields.

### Ashby Feedback (if configured and applicationId known)
```
application_feedback_list(applicationId: app_id)
```
Returns: all submitted feedback — reviewer name, score (1-4: Strong No → Strong Yes), written feedback, interview type, submission date. Check this to determine if feedback has been submitted and what the scores are.

### Gmail
```
gmail_query_emails(user_id: "<hiring manager email from user.md>", query: "newer_than:14d {candidate name or email}")
```
Returns: email threads, last contact, who replied last, draft status.

### Calendar
```
calendar_get_events(user_id: "<hiring manager email from user.md>", calendar_id: "primary", time_min: <2 weeks ago>, time_max: <4 weeks ahead>, timezone: "<timezone from user.md>")
```
Then search the returned events for the candidate's name; the tool has no text filter.
Returns: scheduled interviews, responseStatus (accepted/needsAction/declined).

### Gmail Drafts
```
gmail_list_drafts(user_id: "<hiring manager email from user.md>", query: "{candidate name or email}")
```
Returns: unsent draft replies.

## Step 3: Merge into unified view

Combine all results into this structure:

```
## {Name}

### Identity
- **Email**: {from WAAS or Ashby}
- **Location**: {from WAAS}
- **Role**: {role} | {experience} years
- **Work Auth**: {us_authorized} | Visa: {us_visa_sponsorship}
- **LinkedIn**: {url}
- **WAAS Profile**: {profile_url}

### Pipeline Status
- **WAAS State**: {state} (since {state_changed_at})
- **Ashby Stage**: {stage} ({status})
- **Applied**: {applied_at} for {job_titles}

### Feedback
- **{Reviewer name}**: {score}/4 ({Strong No/No/Yes/Strong Yes}) — {one-line summary of written feedback}
- **{Reviewer name}**: {score}/4 — {one-line summary}
(If no feedback submitted, note "No feedback submitted")

### Communication
- **Last email**: {date} — {who sent it, subject}
- **Last WAAS message**: {date} — {from_candidate or from_company}
- **Company messaged at**: {date or "never"}
- **Draft pending**: {yes/no}

### Upcoming
- **Next interview**: {date, type, responseStatus}

### Background
- **Current**: {title} @ {company}
- **Previous**: {positions summary}
- **Education**: {school, degree}
```

## Step 4: Handle partial failures

If any source fails (API down, no results), include what you have and note the gap:
- "WAAS API: not configured" or "WAAS API: token expired"
- "Ashby: no candidate found"
- "Gmail: no threads found"
- "Calendar: no events found"

Never fail entirely because one source is down. Present what you have.

## Step 5: Deduplication rules

- If a candidate appears in both WAAS and Ashby, prefer WAAS for profile data (more detailed) and Ashby for pipeline stage.
- If email differs between sources, note both.
- WAAS `state` and Ashby `stage` are independent — show both.
