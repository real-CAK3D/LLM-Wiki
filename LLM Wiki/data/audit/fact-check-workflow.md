---
type: audit-workflow
status: current
tags:
  - color/audit-mid
  - lint
  - audit
  - fact-check
  - llm-wiki
  - color/security-mid
aliases:
  - Fact Check Workflow
created: 2026-06-02
last_updated: 2026-06-02
sources:
  - LLM Wiki/WIKI-SCHEMA.md
source_count: 1
confidence: high
graph_group: audit
---

# Fact Check Workflow

**Summary**: Rules for keeping raw AI conversations separate from verified current-state wiki knowledge.

**Sources**: `LLM Wiki/WIKI-SCHEMA.md`

**Last updated**: 2026-06-02

---

## Core Rule

Raw AI conversations are source material, not current truth.

This applies to:

- Grok exports.
- Codex memory dumps.
- Hermes/Chronic memory dumps.
- ChatGPT/Perplexity imports.

## Verification Ladder

1. `raw-converted`: imported source text, not verified.
2. `needs-verification`: useful claim found, but not yet checked against source/current state.
3. `current`: checked against source files, live system state, or current web/official docs when needed.
4. `historical`: useful old value kept for timeline/backtracking.
5. `contradicted`: old value replaced by newer verified value.

## When To Fact-Check

Fact-check before promoting a claim into `Knowledge/` or a current wiki entity page when it involves:

- Credentials, usernames, hostnames, IP addresses, ports, SSH paths, Tailscale paths.
- Pricing, product limits, software versions, APIs, plugin behavior, or external services.
- Health, legal, financial, or security-sensitive decisions.
- Any claim where a newer source contradicts an older one.

## How To Fact-Check

- Prefer live local checks for local devices and vault state.
- Prefer source files already in `raw` when the claim came from a saved source.
- Use current official docs or authoritative sources for external products/services.
- Record the verified value, the source, and the date checked.
- Keep older values linked in a history section.

## Related Pages

- [[Wiki Lint Workflow]]
- [[AI Memory]]
- [[Knowledge]]
- [[Credentials]]

