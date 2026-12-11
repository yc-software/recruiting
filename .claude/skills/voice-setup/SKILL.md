---
name: voice-setup
description: |
  Builds recruit-config/voice.md from the hiring manager's own sent candidate emails, so every
  draft sounds like them. Use when the user says "voice setup", "learn my voice", "make drafts
  sound like me", when voice.md is missing, or when called by /setup.
allowed-tools:
  - Read
  - Write
  - Edit
  - mcp__google-workspace__gmail_query_emails
  - mcp__google-workspace__gmail_get_email
  - mcp__claude_ai_Gmail__gmail_search_messages
  - mcp__claude_ai_Gmail__gmail_read_message
  - mcp__waas__job_list
  - mcp__waas__pipeline_show
  - mcp__waas__candidate_messages_list
---

# Voice Setup

Drafts should sound like the hiring manager, not like a template and not like anyone else. This skill learns the voice from mail they actually sent.

## Procedure

1. **Find candidate emails you sent.** Collect about 30 recent sent messages to candidates:
   - Gmail `in:sent` to the email addresses of people in your WaaS pipelines (`pipeline_show` per job, then their emails), plus
   - your company-sent messages in WaaS conversations (`candidate_messages_list`, `from_candidate: false`) if you message there.
   Mix situations: first outreach, scheduling, follow-ups after calls, declines. Skip forwards, internal mail and one-word replies.
2. **Read them in full** and extract:
   - typical length and paragraph count;
   - greeting and sign-off;
   - "I" vs "we";
   - openings and phrases you repeat (quote them);
   - things you never do (e.g. no exclamation marks, never "circle back");
   - how you pitch the role and company (facts go to `jobs/<role>.md`, not here).
3. **Write `recruit-config/voice.md`** using `voice.md.example` as the shape. Quote real lines; don't paraphrase them into something blander. Keep the situation skeletons table.
4. **Show a summary** (5-8 lines) and two sample drafts (a first outreach and a scheduling reply) written from the new file. Ask: "Sound like you? Tell me what's off." Apply edits to `voice.md`.

## Rules

- Never copy a candidate's words into the voice file -- only the hiring manager's.
- Don't store email bodies; store patterns and short quotes.
- If fewer than ~10 sent candidate emails exist, say so, write a provisional `voice.md`, and rely on the learning loop (`approval.md` §6) to fill it in.
- Re-run any time; it rewrites the generated sections and keeps the "Learned rules" section.
- When called from `/setup`, return to it after the voice check instead of ending the session.
