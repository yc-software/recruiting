# Draft-for-Approval Contract

Every skill and both scheduled loops (`/morning-checkin`, `/ping`) follow this file. If a skill says something different, this file wins.

The idea: the assistant does the work up front and you approve it. You should rarely have to compose anything. You should never find out after the fact that something was sent.

## 1. Every item arrives as a complete package

When the assistant surfaces a candidate that needs you, it brings everything needed to act in one reply:

```
3. Jane Doe -- Screen, replied 2 days ago with times
   Why: she offered Tue 10-12 or Wed 2-4; you haven't answered.
   Holds/flags: none (or: FLAG -- profile not shared yet; see gates.md)
   Draft (Gmail, in her thread): "Tuesday at 10:30 works..."
   Invite: Tue 10:30-11:00, video link from user.md -- created only after she confirms
   WaaS: note "2026-03-03 -- proposed Tue 10:30 by email" (written when you approve)
```

Fields: **why** (what's pending and since when), **holds/flags** (from `gates.md`), **the draft**, **the invite** (if any), **the WaaS update/note**. Missing a field means the package isn't ready. Say what's missing instead of guessing.

## 2. Nothing is ever sent by a scheduled run

- Scheduled runs (`/morning-checkin`, `/ping`, anything started by cron/launchd/`claude -p`) **read, draft and post**. They never send an email, send a WaaS message, archive a candidate, move a stage or delete a draft.
- Sends happen only when you type `s N` in a **live** session, or when you hit Send yourself on a Gmail draft.
- The headless runner (`scripts/recruit-loop.sh`) enforces this by disallowing every send, archive and stage-move tool. Don't remove that list.

### Paths that used to act without a held draft (now closed)

| Old behavior | Now |
|---|---|
| Watch reply "ask" **sent** a "what are you building?" email | `ask N` **drafts** the prequalify email and holds it as a package. Sending needs `s N`. |
| Watch reply 👎 **archived** the candidate | 👎 / `x N` only dismisses the item. Archiving is a separate package (`/reject` draft + archive step) that needs `s N`. |
| WaaS messages had no draft step (s/e/? only) and sent immediately | WaaS messages are **held in chat as a package** until `s N` in a live session. There is no WaaS draft object, so the held text in the package *is* the draft. |

## 3. Gmail drafts up front (opt-in)

`auto_gmail_drafts` in `user.md`:

- `false` (default): drafts live in the package (chat/Slack) until you reply `d N`, which creates the Gmail draft.
- `true`: loops create the Gmail draft **at the moment they build the package** for stage-triggered steps (see `stages.md`), so you can review and hit Send from your phone. Each one is recorded in the open-drafts list (`recruit-state/open-drafts.json`) with candidate, thread ID, draft ID, step and date.

Either way, a Gmail draft is never sent by the assistant outside a live `s N`.

## 4. One reply grammar everywhere

Same words in the terminal, in Slack, and in every skill. `N` is the package number; lists work (`s 1, 3`).

| Reply | Meaning |
|---|---|
| `s N` | Send package N (live session only). Does every step in the package: send, invite if confirmed, WaaS note/stage, Ashby if configured. |
| `d N` | Create (or keep) the Gmail draft for N; don't send. |
| `e N <edit>` | Change draft N as described, re-show it. Offer the edit as a voice rule (see §6). |
| `x N` | Drop N. Nothing is sent. If a Gmail draft exists for N, ask before deleting it. |
| `N b` | Use alternate hook/option b for N. |
| `ask N` | Turn N into a prequalify email (ask about the specific gap, no meeting time offered). Held for `s`. |
| `ok <name>: <reason>` | Override a hold for this person. Saved to `people.md`, mirrored as a WaaS note. |
| `hold <name>: <reason>, revisit <date>` | Snooze this person until the date. Saved to `people.md`, mirrored as a WaaS note. |
| free text | Treat as instructions for the item(s) it names. |

In Slack, `s N` from a scheduled run is answered with: "Draft N is in Gmail -- send it there, or `s N` in a live session." (WaaS-only items wait for the live session.)

## 5. Every action is recorded in WaaS

- Before proposing anything for a candidate, read their WaaS notes and the open-drafts list. Don't redo what's recorded.
- After any action (sent, drafted, invited, archived, held, overridden), write a dated WaaS note (`candidate_note_create`), e.g. `2026-03-03 -- sent tech-screen scheduling email (Gmail)`. Read it back to verify.
- If the candidate isn't in WaaS (e.g. a warm intro by email), say so in the package and keep the record in Ashby if configured; otherwise in the thread itself.

## 6. Voice learning loop

When you edit a draft (`e N ...`, or by rewording it in Gmail before sending), the assistant proposes the edit as a rule for `voice.md` ("You replaced 'circle back' with 'checking in' -- add 'never: circle back'?"). It saves the rule only on a yes.

## 7. Graduation (optional, off by default)

After `graduate_after` (in `user.md`) unedited approvals of one step type (e.g. scheduling confirmations), the assistant may **propose** letting that step type auto-create its Gmail draft without asking. "Auto-draft" still never means auto-send. Step types listed in `never_graduate` (default: outreach, rejections) are never proposed.
