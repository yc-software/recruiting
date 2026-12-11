# Changelog

What changed in each round of the recruiting toolkit, newest first.

## 2026-12-11 -- Founder-facing loops, held drafts, WaaS as record and trigger

The toolkit is now written for any founder to run, and the three parts that save the most time -- the morning check-in, the hourly ping and pre-drafted emails -- are the headline.

### Added

- **`/morning-checkin`** (scheduled): one daily post that leads with "Needs you today" -- numbered packages with drafts ready, answered `s`/`d`/`x` by number -- then interviewer feedback to chase, people you're waiting on, an optional weekly funnel line and a "Done for you" footer.
- **`/ping`** (scheduled, default hourly in working hours): checks Gmail, the latest messages in conversations you're already in, and WaaS stage moves; prepares a package for anything new and stays silent otherwise. State lives in `recruit-state/`, so restarts never re-post old items.
- **`recruit-config/approval.md`**: one draft-for-approval contract and reply grammar for every skill (`s`, `d`, `e`, `x`, `N b`, `ask`, `ok`, `hold`). Scheduled runs read, draft, record and post; they never send, archive, move a stage or delete a draft.
- **`scripts/recruit-loop.sh`**: headless runner (`claude -p`) for the two loops, with every send, archive, stage-move and calendar-write tool on a deny list. Schedule it with cron or launchd; logs go to `recruit-state/logs/`.
- **`stages.md.example`**: your WaaS stages mapped to the next step to prepare and the clocks (nudge, close-out, feedback chase, stalled offer), plus the intake gut check on every new In Review add.
- **`gates.md.example`**: holds in three buckets -- hard hold, flag but draft, not a gate -- shipped empty for you to fill. Per-person `ok`/`hold` overrides go to `people.md`.
- **`recruit-config/preflight.md`**: the check every draft passes before you see it -- holds, "already done?", prior contact, facts traceable to the record, right recipient and thread, real open slots, formatting and voice -- then verification after acting.
- **`/voice-setup`** and **`voice.md.example`**: learns your voice from your own sent candidate emails; edits you make to drafts are offered back as voice rules.
- **`/setup`**: interviews you and writes every config file itself -- roles, WaaS stages and clocks, holds, voice (via `/voice-setup`), check-in time and ping hours, WaaS/Gmail/Calendar/Slack/Ashby connections, `user.md` -- then generates and (with your OK) installs the cron/launchd entries for the loops. Safe to re-run: shows what's set and only asks about gaps.
- **`recruit-config/config-check.md`**: every skill checks first whether its config is missing or still a template; in a live session it offers `/setup`, in a scheduled run it posts one "setup incomplete" line and exits.
- **`CLAUDE.md` and `AGENTS.md`**: tell Claude Code (and other agents) to offer `/setup` on a first session and to start it whenever a skill finds missing or template-only config.
- **`jobs/role.md.example`**: a generic per-role template (bar, must-haves, pitch, which jobs the loops watch).
- **Optional `auto_gmail_drafts`** in `user.md`: stage-triggered drafts land in Gmail up front so you can review and send from your phone. Still never sent by the assistant.

### Changed

- **WaaS is the record and the trigger.** Every action gets a dated WaaS note, read back to verify; notes and the open-drafts list are read before anything is proposed. Stage moves on the WaaS board trigger the next step. Jobs are discovered at run time instead of hardcoded.
- **Ashby is optional** and treated as a mirror when configured.
- **`/triage`** is now the morning check-in on demand. `/pipeline`, `/outreach`, `/reply`, `/reject`, `/schedule`, `/review-applicants` and the lookup skills follow the approval contract and pre-flight check.
- **Templates became situation skeletons** filled in your voice, rather than one person's fixed wording. `playbook.md` was cut down to the shared rules.
- **`user.md.example`** gained loop settings (check-in time, ping interval, working hours, delivery to terminal or Slack, weekly funnel, optional draft graduation) and per-round interviewers.
- **`README.md`** rewritten around the current process and tooling; "Getting started" now leads with `/setup`.
- **`.gitignore`** now covers `stages.md`, `gates.md`, `voice.md`, `people.md` and `recruit-state/`.

### Removed

- **`/recruit-watch`** -- replaced by `/ping`.
- Three paths that could act without a held draft: a watch reply of "ask" that sent an email, a thumbs-down that archived a candidate, and WaaS messages that sent with no draft step. All are now held packages that need `s N`.
- Everything specific to one hiring manager or company: names, company pitch, office and onsite logistics, job IDs, scheduling habits, personal voice patterns, and the old role-specific job example.

### Fixed

- Dead references (an old playbook path and missing job files), stray config text in every skill header, `open-profiles` frontmatter, and the rule for when to use curl versus an MCP tool.
