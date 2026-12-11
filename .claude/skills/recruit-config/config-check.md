# Config Check (before any skill does real work)

Every recruiting skill runs this first. It answers one question: is this founder's config real enough to act on? If not, the skill hands off to `/setup` instead of guessing. Cheap: file reads only, plus one `health_check`.

## What counts as missing or template-only

| File | Required by | Fails when |
|---|---|---|
| `user.md` | every skill | missing; or Hiring Manager still has template values (`Your Name`, `you@yourcompany.com`, `Your Company`) |
| `jobs/*.md` | every skill except `/inbox-archive` | no file other than `role.md.example`; or a role file still has `<Role Title>` or `<from job_list>` placeholders in "Where it lives" / "The bar" |
| `stages.md` | `/morning-checkin`, `/ping`, `/triage`, `/pipeline`, `/outreach`, `/reply`, `/schedule` | missing |
| `gates.md` | any skill that drafts | missing; or every bucket is still only the commented examples (no rule lines and no `- (none yet)`) |
| `voice.md` | any skill that drafts | missing; or still has `<e.g. ...>` / `<quote ...>` placeholders in Shape |
| Slack section of `user.md` + token in `CLAUDE.local.md` | loops, only when `deliver_to: slack` | `your-channel-id` / `your-bot-user-id` still present, or no token in `CLAUDE.local.md` |
| `ashby.md` | skills that mirror to Ashby, only if `ashby.md` exists | still has `<your-...>` placeholders (a missing `ashby.md` is fine -- it means "no Ashby") |
| WaaS connection | every skill except `/inbox-archive` | `health_check` is not `ok` |

`people.md` is never required -- it's created on the first `ok`/`hold`.

A "placeholder" is any value copied unchanged from the `.example` file: angle-bracket text like `<...>`, or the template's sample identity values above. When unsure, diff the file against its `.example`; identical content is template-only.

## What to do with the result

- **All pass** -> carry on silently. Don't mention the check.
- **Live session, something fails** -> stop before any drafting or lookups. Say in one line what's missing ("Setup isn't finished: no roles yet and `gates.md` is still the template.") and offer `/setup`, which only asks about the gaps. If the founder declines, do only what the passing config supports and say what you skipped.
- **Scheduled run (`recruit-loop.sh`), something fails** -> don't draft and don't guess. Post (or print, per `deliver_to`) one line -- "Recruiting loop paused: setup incomplete (<items>). Run /setup in a live session." -- at most once per day (track `config_check_warned` in `recruit-state/`), then exit.
- **Only optional items fail** (Slack, Ashby) -> carry on without them and note it in the `Skipped:` footer.
