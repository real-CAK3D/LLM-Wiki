# CAK3D Creations LLM Wiki Schema

**Summary**: Operating rules for the CAK3D Creations living knowledge system.

**Last updated**: 2026-06-02

---

## Purpose

This vault is a layered memory system maintained by Codex, Hermes, and future agents.

- `raw/` stores immutable source material.
- `wiki/` stores synthesized, linked, source-backed knowledge.
- `data/` stores structured operational data, including credentials and current-state records.
- `templates/` stores markdown page patterns.
- `Knowledge/` stores direct, current, ready-to-use reference pages.
- `AI/`, `Terminal/`, `Automation/`, `Development/`, `Websites/`, and `Sales/` are front-facing command-center subsystems.

## Core Rules

- Never modify files inside `LLM Wiki/raw/`.
- Preserve original raw filenames.
- Add timestamps through folder placement, metadata, or companion source-summary pages.
- Use lowercase hyphenated filenames for managed wiki pages.
- Every managed page should have YAML frontmatter.
- Every managed page should link to at least one hub/MOC page where possible.
- Current information should be marked clearly, while old information remains traceable through history links.
- When new information contradicts old information, mark the newer dated information as current and link to the older source/history entry.
- Sensitive information may be stored in `LLM Wiki/data/credentials/` for now.
- `Knowledge/` pages should show current ready-to-use information first, with links to deeper wiki/history pages.

## Raw AI Conversation Paths

AI conversation sources should use deeply nested date paths when possible:

```text
LLM Wiki/raw/ai-conversations/YYYY/month/weekday/original-filename
```

Example:

```text
LLM Wiki/raw/ai-conversations/2026/january/monday/chatgpt-export.md
```

The source-summary page may add a timestamped canonical title such as:

```text
260105-1432-chatgpt-oracle-vm-setup.md
```

## Managed Page Frontmatter

Use this basic shape unless a template says otherwise:

```yaml
---
type: page-type
status: current
tags: []
aliases: []
created: 2026-06-02
last_updated: 2026-06-02
sources: []
source_count: 0
confidence: medium
graph_group: uncategorized
---
```

## Required Hubs

Create and maintain MOC hub pages for major systems:

- `[[AI]]`
- `[[AI Conversations]]`
- `[[Automation]]`
- `[[Credentials]]`
- `[[Development]]`
- `[[Devices]]`
- `[[Environments]]`
- `[[Future]]`
- `[[Knowledge]]`
- `[[Networks]]`
- `[[Projects]]`
- `[[Sales]]`
- `[[Terminal]]`
- `[[To-Do]]`
- `[[VMs]]`
- `[[Websites]]`

## Ingest Workflow

1. Read the full source from `raw/`.
2. Identify source type, timestamp, entities, devices, projects, credentials, and contradictions.
3. Discuss major takeaways with the user before writing broad changes.
4. Create or update a source-summary page in `wiki/`.
5. Create or update entity/concept pages.
6. Update relevant MOC hub pages.
7. Update `wiki/index.md`.
8. Append an entry to `wiki/log.md`.
9. If current operational details changed, update the matching `Knowledge/` page.

## Query Workflow

1. Read `wiki/index.md`.
2. Read relevant MOC pages and entity pages.
3. Answer with links to wiki pages and source references.
4. If the answer creates reusable knowledge, offer to save it back into the wiki.

## Lint Workflow

Check for:

- Missing frontmatter.
- Orphan managed pages with no hub links.
- Concepts mentioned without pages.
- Contradictions between current and historical facts.
- Stale current-state values.
- Missing source references.
- Broken wiki-links.
- Pages that do not follow their template.

Use `LLM Wiki/tools/audit-llm-wiki.ps1` for repeatable automated checks. The script writes dated reports under `LLM Wiki/data/audit/`.

Duplicate handling:

1. Keep the clearest current page.
2. Link duplicate or older pages to the kept page.
3. Mark the older page as `historical` or `duplicate`.
4. Archive only after the user confirms the merge/archive decision.

## ZIP Source Workflow

ZIP files are allowed in `LLM Wiki/raw/` as immutable source archives.

- Store the original ZIP as the source of truth.
- Do not explode unnamed internal files directly into graph notes.
- For Grok exports, use `LLM Wiki/tools/import-grok-zip.ps1`.
- Grok ZIP imports should read `prod-grok-backend.json`, create titled conversation markdown pages by date, write an import manifest, and create a source summary page.
- Internal asset files named `content` should remain inside the ZIP unless a specific asset is needed later.

## Fact-Check Workflow

Raw AI conversations are not current truth by default. They are source material.

Before promoting information from a raw AI conversation into `Knowledge/` or a current wiki entity page:

1. Check whether the claim is already supported by a raw source, live local state, or newer wiki page.
2. For unstable external facts such as pricing, product limits, software versions, APIs, laws, or service behavior, verify against current authoritative sources.
3. Mark unverified but useful claims as `needs-verification`.
4. Mark newer verified values as `current`.
5. Preserve older values as `historical` or `contradicted` with links to the newer value.

See `LLM Wiki/data/audit/fact-check-workflow.md`.
