# Recruiting Playbook

The shared operating rules for every skill. Read this once per session, along with `approval.md` (how anything gets approved) and `preflight.md` (the check every draft passes).

Your company's specifics live in your own config, not here: `user.md` (you, loops, scheduling preferences), `stages.md` (what each WaaS stage triggers), `gates.md` (holds), `voice.md` (how you write), `jobs/<role>.md` (the role, the bar, the pitch).

## The three loops

This toolkit is built around a push, not a pull. You shouldn't have to ask "what's going on?" -- the work arrives already done.

1. **Morning check-in** (`/morning-checkin`, scheduled daily). One post that leads with **Needs you today**: numbered packages with drafts ready, answered `s 1, 3` / `d 2` / `x 4`.
2. **Hourly ping** (`/ping`, default every hour in working hours). Checks Gmail and the latest messages in conversations you're already in, plus WaaS stage moves. Prepares drafts for anything new. Silent when nothing is new. State lives in a file.
3. **Drafts waiting for your OK.** Every email is pre-drafted and held. Nothing is sent without `s N` in a live session (or you hitting Send in Gmail).

The on-demand skills (`/triage`, `/pipeline`, `/reply`, `/outreach`, ...) use the same packages, the same reply grammar and the same pre-flight check.

## Scope: conversations you're in

The loops watch people you're actually in a conversation with:

- people you reached out to;
- people you introduced, or who were introduced to you;
- people who applied or messaged you and whom you moved into a WaaS stage;
- anyone whose WaaS stage changed since the last run.

They do **not** surface cold inbound you haven't engaged, platform marketing, sourcing digests or automated reminders. `/review-applicants` is where you go through new applicants on purpose.

## The split-brain problem

You work in Gmail, WaaS, your calendar and (maybe) Ashby directly, often from your phone, without telling the assistant. So:

1. Data goes stale within minutes. **Re-query before presenting, suggesting or acting.** Never answer from memory of earlier in the session.
2. Before flagging anything as "waiting on you", check sent mail (by email **and** name) and drafts -- you may already have replied.
3. If a draft the assistant made is gone, you either sent it or deleted it. Check Sent before re-drafting.

## Data source transparency

Every view ends with one line saying what was checked and what was skipped:

```
Checked: WaaS (3 jobs, 41 candidates), Gmail inbox/sent/drafts (7d), Calendar (2 wks), Ashby (22 active) -- Skipped: none
```

If a source failed, say so. Partial data presented as complete is worse than none.

## Priority order (people waiting on you first)

1. Scheduling replies (someone offered or confirmed times)
2. Post-interview decisions and feedback chases
3. Candidate questions
4. Stage-triggered steps (from `stages.md`)
5. Nudges and close-outs on the clocks in `stages.md`
6. New outreach

## Tables

When a list is shown, use one row per candidate:

| # | Candidate | Background | WaaS stage | Last exchange | Waiting since | Package |
|---|---|---|---|---|---|---|

Background is one line (role @ company, location if relevant). Show archived candidates struck through, never silently dropped.

## Candidate Q&A

Keep your standard answers in `jobs/<role>.md` (remote policy, interview process, visa, timeline, AI-in-interview policy). Draft from those. Anything new, legal or visa-complex -> flag it for you instead of answering.

## Tools and formatting

- **Gmail drafts:** create with the HTML-capable draft tool (`mcp__claude_ai_Gmail__gmail_create_draft`, `contentType: "text/html"`, `<p>` per paragraph). The plain-text tool hard-wraps at ~78 characters. Reply in the existing thread (`threadId`).
- **Sending a Gmail draft** (live `s N` only): `mcp__gmail-drafts__gmail_send_draft(draftId)`.
- **WaaS:** see `waas.md` (including the inbound reply-address gotcha).
- **Slack:** the only sanctioned non-MCP call is posting with your own bot token via `curl` (`ping` and `morning-checkin` show how), because a Slack MCP posts as you and doesn't notify you. Everything else goes through MCP tools.
- **Calendar:** never create an invite before the candidate confirms a time. Use the invite title and video link from `user.md`.
- **Dates:** compute the day of week; never guess. Flag ambiguous dates ("Thursday" -- which one?).
