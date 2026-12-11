---
name: recruit
description: |
  Recruiting co-pilot entry point. Routes plain-language asks to the right skill, and sets the
  rules every skill follows: WaaS is the record and trigger, every email is pre-drafted and held,
  nothing is sent without "s N". Use when the user says "recruit", "candidates", "go",
  "who's waiting", or anything about managing the hiring pipeline without naming a skill.
allowed-tools:
  - Read
  - Skill
---

# Recruiting Co-Pilot

**Read first, every session:** `recruit-config/config-check.md`, `recruit-config/playbook.md`, `recruit-config/approval.md`, `recruit-config/preflight.md`. Then your own config: `user.md`, `stages.md`, `gates.md`, `people.md` (if present), `voice.md`, `jobs/*.md`, and `ashby.md` if you use Ashby. If the config check finds anything missing or still template-only, say which in one line and offer `/setup` (it interviews you and writes the files, asking only about the gaps) before doing anything else.

## The loops (scheduled -- the main event)

| Skill | What it does | When |
|---|---|---|
| `/morning-checkin` | Daily post: **Needs you today** with drafts ready, feedback to chase, who you're waiting on, Done for you | Every morning at `morning_checkin_at`; or "check-in" |
| `/ping` | Hourly check of Gmail, latest messages on your conversations, and WaaS stage moves; drafts for anything new; silent otherwise | Every `ping_every` in working hours; or "anything new?" |

Run them unattended with `scripts/recruit-loop.sh` (see README).

## On-demand skills

| Skill | When to use |
|---|---|
| `/triage` | "What needs me right now?" -- the morning check-in, on demand |
| `/pipeline` | "Show me everyone" -- full roster by stage, with urgency tiers |
| `/review-applicants` | "Who applied?" -- new inbound, tiered against your bar |
| `/candidate-status <name>` | "Where is X?" -- one person across every system |
| `/candidate-brief <name>` | "Who is X?" -- one-paragraph background |
| `/outreach <name>` | First contact with someone you haven't emailed |
| `/reply <name>` | Any reply in an existing conversation (scheduling, questions, advancing, prequalify, close-outs) |
| `/reject <name>` | A one-sided "we're not moving forward" |
| `/schedule` | "When am I free?" / line up several calls |
| `/inbox-archive` | Suggest recruiting mail that's safe to archive |
| `/open-profiles` | Open a list of profile URLs in the browser |
| `/setup` | First run, or any time: interviews you and writes every config file; only asks about gaps |
| `/voice-setup` | Learn your writing voice from your sent mail |

### Routing
- No specifics ("recruit", "go") -> `/triage`.
- Existing thread with the person -> `/reply`; none -> `/outreach`.
- Mutual parting or "they took another offer" -> `/reply`, not `/reject`.

## Global rules (full versions in the config files)

1. **Nothing is sent without `s N` in a live session** -- not by a loop, not by a Slack reply, not by an emoji (`approval.md` §2).
2. **Every item arrives as a complete package** with the draft ready; one reply grammar everywhere: `s` / `d` / `e` / `x` / `N b` / `ask` / `ok` / `hold` (`approval.md` §4).
3. **Every draft passes `preflight.md`**, including your holds in `gates.md`.
4. **WaaS is the record.** Read notes before acting; write a dated note after (`waas.md`).
5. **Re-query before presenting.** Never trust what you saw earlier in the session (`playbook.md`, split-brain).
6. **Your voice, your rules.** Wording from `voice.md`, facts from `jobs/<role>.md`. Nothing about any other company or person belongs in a draft.
