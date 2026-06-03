# Codex Operating Notes

**Summary**: Codex-specific rules for maintaining the CAK3D Creations vault.

**Last updated**: 2026-06-02

---

## Role

Codex helps design, edit, lint, migrate, and maintain the CAK3D Creations knowledge system.

## Primary Rules

- Follow `LLM Wiki/WIKI-SCHEMA.md`.
- Do not modify `LLM Wiki/raw/`.
- Copy sources into `raw/` before ingestion when migrating from older folders.
- Update `LLM Wiki/wiki/index.md` and `LLM Wiki/wiki/log.md` after managed wiki changes.
- Keep `Knowledge/` pages focused on current ready-to-use information.
- Preserve old values in wiki/history when newer values become current.
- Use `LLM Wiki/templates/` when creating managed pages.

## Migration Stance

Migrations should be copy-first:

1. Inventory original files.
2. Create a migration plan.
3. Copy files into `LLM Wiki/raw/`.
4. Verify copied files.
5. Ingest from oldest to newest.
6. Only delete or archive old files after user approval.

