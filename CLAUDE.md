# Claude Code instructions

@AGENTS.md

The file above (`AGENTS.md`) is the single source of instructions for every agent working in this repo. The short version, in case it isn't loaded:

- **First session:** run `.claude/skills/recruit-config/config-check.md`. If anything is missing or still a template, offer `/setup` before anything else.
- **Any skill** whose config is missing or template-only starts `/setup` first (it only asks about the gaps), then carries on.
- **Nothing is sent without the founder's explicit `s N`.**
