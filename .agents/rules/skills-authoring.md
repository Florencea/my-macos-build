---
trigger: glob
globs: "plugins/**, .agents/rules/**"
description: Schema, budget, and authoring invariants for Antigravity Plugins, Skills, and Rules in this repository.
---

# Antigravity Plugins, Skills & Rules Authoring Rules

- **Scope & Separation**: Package global customizations under `plugins/<plugin-name>/` (deployed to `~/.gemini/config/plugins/`). Keep rules focused on durable principles and hard guardrails; delegate fast-changing APIs to `<tool> --help`, `node_modules/**/*.d.ts`, or two-stage `llms.txt` lookups.
- **Manifest (`plugins/<plugin-name>/plugin.json`)**: Allowed top-level keys only: `name`, `description`, `logo`, `suggestedPrompts`, `displayName`, `version`, `author`, `homepage`, `repository`, `disabled`. Required: `name` (matches folder name), `description`, `repository` (`https://github.com/Florencea/my-macos-build` for managed-plugin pruning). `suggestedPrompts`: max 3 non-empty items.
- **Plugin Rules (`plugins/<plugin-name>/rules/`)**:
  - `rules/AGENTS.md`: Plain Markdown **without YAML frontmatter** (always active). Keep strictly under **8 KB** (target `<= 3 KB`).
  - `rules/<name>.md`: Named glob rule with YAML frontmatter (`trigger: glob`, comma-separated POSIX `globs`, `description`).
- **Plugin Skills (`plugins/<plugin-name>/skills/<skill-name>/SKILL.md`)**: Required YAML frontmatter: `name` (matches parent folder) and concise `description` (~100-150 chars stating capability + trigger). Optional `compatibility`. Never set `trigger` in skills. Place bulky tables in `references/` and link via relative paths (`./references/...`).
- **Verification & Sync**: Run `./scripts/install.sh --sync && ./scripts/verify.sh --check-sync` to validate and deploy locally.
