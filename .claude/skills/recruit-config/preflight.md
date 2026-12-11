# Pre-flight Check (every draft, every time)

Run this on every draft before it is shown to the hiring manager -- in live skills and in the scheduled loops. A draft that fails any check is fixed or not shown. Never present a draft with a known failure "for review".

## A. Before drafting: should there be a draft at all?

1. **Holds** -- check the candidate against `gates.md` and `people.md`.
   - **Hard hold** -> no draft. Show a one-line ask instead ("Hold: <reason>. `ok <name>: <reason>` to proceed.").
   - **Flag but draft** -> draft, and put the flag in the package's Holds/flags line.
   - **Not a gate** -> proceed silently.
   - A `hold` in `people.md` with a future revisit date -> skip until then. An `ok` override -> proceed.
2. **Already done?** -- read the WaaS notes, the open-drafts list, Gmail **sent** (search by email address **and** by name; name-only searches miss mail), Gmail **drafts**, and the calendar. If the step was already taken, or a draft already exists, don't draft it again.
3. **Prior contact** -- search sent mail for any earlier contact with this person (by email and name). If found, this is a follow-up in that thread, not a new outreach.

## B. Checking the draft itself

4. **Every fact traces to the record.** Each claim about the candidate, the history or the timeline is backed by an email, a WaaS/ATS record or something the hiring manager said. No invented apologies ("sorry for the delay" when there was none), no invented history, no invented interest.
5. **Right recipient, right thread.** The To address is current (scan the thread for "please use my other email"). Replies go in the existing thread (`threadId`); a new thread only when there is no prior exchange.
6. **Offered slots are real.** Every proposed time is free on the calendar right now, and not already offered to someone else in another open draft. Day-of-week is computed, not guessed. Times include the timezone.
7. **Formatting.** HTML body (`<p>` per paragraph), no hard wraps inside a paragraph. ASCII punctuation if your Gmail tool mangles unicode.
8. **Voice.** Matches `voice.md` (greeting, sign-off, length, we/I). Contains none of the hiring manager's banned words/phrases from `voice.md`.
9. **Calendar invites** are created only after the candidate confirms a time.

## C. After acting

10. Re-query to verify: the draft exists (and its threadId matches), the email is in Sent, the event exists with the right attendees, the WaaS note/stage reads back correctly. Report what you verified.

## Calendar status words

Only say "scheduled" or "confirmed" when the candidate's `responseStatus` is `accepted`. `needsAction` = "invite sent, not yet accepted". `tentative` and `declined` are reported as such.

## When you don't know, say so

| Situation | Wrong | Right |
|---|---|---|
| ATS can't see interview schedules | "No interview scheduled" | "Stage is Screen; schedule not visible from the ATS -- checked calendar: none found" |
| Invite pending | "Scheduled Mon 4pm" | "Invite sent for Mon 4pm, not yet accepted" |
| Draft made earlier | "Draft ready" | Re-check drafts list, then report |
| Background unknown | "Full-stack engineer" | "Background unknown -- no profile, intro or thread detail" |
