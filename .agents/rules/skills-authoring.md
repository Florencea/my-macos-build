---
trigger: glob
globs: "plugins/**, .agents/rules/**"
description: Schema, budget, and authoring invariants for Antigravity Plugins, Skills, and Rules in this repository.
---

# Antigravity Plugins, Skills & Rules Authoring Rules

- **Scope & Separation**: Package global customizations under `plugins/<plugin-name>/` (deployed to `~/.gemini/config/plugins/`). Keep rules focused on durable principles and hard guardrails; delegate fast-changing APIs to `<tool> --help`, `go doc`, `node_modules/**/*.d.ts`, or two-stage `llms.txt` lookups.
- **Manifest (`plugins/<plugin-name>/plugin.json`)**:
  - Allowed top-level keys only: `name`, `description`, `logo`, `suggestedPrompts`, `displayName`, `version`, `author`, `homepage`, `repository`, `disabled` (omit unknown keys silently discarded by the loader).
  - Required: `name` (lowercase kebab-case matching folder name), `description`. `suggestedPrompts`: max 3 non-empty items.
- **Plugin Rules (`plugins/<plugin-name>/rules/`)**:
  - `rules/AGENTS.md`: Plain Markdown **without YAML frontmatter** (always active). Keep strictly under **8 KB** (target `<= 4 KB`) to protect the always-on rules budget.
  - `rules/<name>.md`: Named glob rule with YAML frontmatter (`trigger: glob`, comma-separated POSIX `globs`, `description`).
- **Plugin Skills (`plugins/<plugin-name>/skills/<skill-name>/SKILL.md`)**:
  - Required YAML frontmatter: `name` (matches parent folder) and concise `description` (~110-160 chars stating capability + trigger). Optional `compatibility`. Never set `trigger` in skills.
  - Place bulky tables or templates in `references/` or `resources/` and link via relative paths (`./references/...`, `./resources/...`).
- **Verification & Sync**: Run `./scripts/verify.sh` to validate manifests, frontmatter, and CI templates; run `./scripts/install.sh --sync && ./scripts/verify.sh --check-sync` to deploy locally.
