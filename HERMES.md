# Hermes Operating Notes

**Summary**: Hermes-specific rules placeholder for future agent behavior.

**Last updated**: 2026-06-02

---

## Role

Hermes will eventually help automate maintenance, scheduled linting, ingestion support, and agent orchestration for the CAK3D Creations knowledge system.

## Current Status

Hermes-specific behavior is intentionally separate from Codex behavior for now.

## Shared Rules

- Use `LLM Wiki/WIKI-SCHEMA.md` as the shared wiki schema.
- Do not modify `LLM Wiki/raw/`.
- Preserve history when updating current-state information.
- Keep credentials centralized in `LLM Wiki/data/credentials/`.

## Future Automation Ideas

- Scheduled wiki lint.
- New-source detection.
- Oldest-to-newest ingestion queue.
- Stale current-state checks.
- Terminal profile verification.

