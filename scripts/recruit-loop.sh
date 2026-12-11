#!/usr/bin/env bash
# Run a recruiting loop unattended: ./scripts/recruit-loop.sh morning-checkin | ping
#
# Scheduled runs may read, draft, write WaaS notes and post. They may NOT send, archive,
# move stages or delete drafts (recruit-config/approval.md §2). The DENY list below enforces
# that even if a skill file is edited. Don't remove entries from it.
set -euo pipefail

SKILL="${1:?usage: recruit-loop.sh morning-checkin|ping}"
case "$SKILL" in morning-checkin|ping) ;; *) echo "unknown loop: $SKILL" >&2; exit 2 ;; esac

cd "$(dirname "$0")/.."
mkdir -p recruit-state/logs

# Allowed: whole MCP servers (deny rules below take precedence), file tools for config and
# recruit-state/, and curl/jq for the Slack bot post.
ALLOW=(
  "Read" "Write" "Edit" "Glob" "Grep"
  "Bash(curl:*)" "Bash(jq:*)" "Bash(date:*)" "Bash(mkdir:*)"
  "mcp__waas" "mcp__ashby" "mcp__google-workspace" "mcp__claude_ai_Gmail"
  "mcp__gmail-drafts" "mcp__claude_ai_Google_Calendar"
)

DENY=(
  "mcp__claude_ai_Gmail__gmail_send_message"
  "mcp__claude_ai_Gmail__gmail_send_draft"
  "mcp__claude_ai_Slack__slack_send_message"
  "mcp__gmail-drafts__gmail_send_draft"
  "mcp__gmail-drafts__gmail_delete_draft"
  "mcp__google-workspace__gmail_archive"
  "mcp__google-workspace__gmail_bulk_archive"
  "mcp__google-workspace__calendar_create_event"
  "mcp__claude_ai_Google_Calendar__gcal_create_event"
  "mcp__claude_ai_Google_Calendar__gcal_update_event"
  "mcp__claude_ai_Google_Calendar__gcal_delete_event"
  "mcp__waas__candidate_message_send"
  "mcp__waas__candidate_status_update"
  "mcp__waas__pipeline_move"
  "mcp__waas__candidate_create"
  "mcp__waas__job_create"
  "mcp__waas__job_update"
  "mcp__ashby__application_change_stage"
  "mcp__ashby__candidate_create"
  "mcp__ashby__application_create"
  "mcp__ashby__interview_schedule_create"
  "mcp__ashby__interview_schedule_update"
  "mcp__ashby__interview_schedule_cancel"
)

claude -p "/$SKILL (scheduled run: never send, archive, move stages or delete drafts)" \
  --allowedTools "${ALLOW[@]}" \
  --disallowedTools "${DENY[@]}" \
  >> "recruit-state/logs/$SKILL.log" 2>&1
