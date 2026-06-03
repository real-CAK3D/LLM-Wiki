---
type: dashboard-plan
status: draft
tags:
  - ai
  - dashboard
  - llm-wiki
  - color/ai-dark
aliases:
  - AI Dashboard Plan
created: 2026-06-02
last_updated: 2026-06-02
sources: []
source_count: 0
confidence: medium
graph_group: ai
---

# AI Dashboard Plan

**Summary**: Draft plan for turning the vault into an AI control dashboard without exposing private data in GitHub.

## Sections

- Agent roster and live status
- LLM Wiki health
- Knowledge quick links
- Terminal/device access
- Automation queue
- Recent changes and recovery notes

## Guardrails

- Keep credentials out of GitHub.
- Keep raw conversation exports out of GitHub by default.
- Keep automation in report-first mode until the vault is stable.
- Require confirmation before delete, archive, prune, move, or force-push actions.

## Next Build Pass

- Decide whether this dashboard is plain Obsidian markdown, a local web app, or both.
- Define which status values come from files, automations, terminal checks, or future MCP/local API tools.
- Add a dashboard index note once the first real status widgets are chosen.
