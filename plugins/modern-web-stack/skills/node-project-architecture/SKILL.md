---
name: node-project-architecture
description: Lean workspace blueprint, modular .agents/rules splitting, human-agent shared npm scripts, strict .npmrc and cooldown governance, and GitHub Actions CI baseline for Node.js and Web projects. Use when scaffolding projects or trimming bloated AGENTS.md.
compatibility: Node.js (Active LTS), fnm, npm, Vite, Vitest, node:test, Playwright, Oxlint, Prettier, Oxfmt (post-1.0), Antigravity
---

# Node.js & Web Workspace Architecture Baseline

Minimal, transparent workspace conventions that stay human-maintainable without an AI agent.

## 1. Modular Documentation & Rules Splitting

Replace monolithic root `AGENTS.md` files with a concise root overview (< 3 KB) plus glob-triggered `.agents/rules/` and on-demand `.agents/skills/`:

- **Global Plugins Own Universal Invariants**: `common-modern-tools` (selection principles, human-agent collaboration, CLI, CI), `macos-modern-tools` (Darwin/Bash 3.2), `modern-web-stack` (`fnm` + Node LTS + bundled `npm`, `.npmrc` cooldown governance, modular Oxc/Prettier/Web UI guardrails), and `modern-go-stack` (Go backend invariants).
- **Project `.agents/rules/` Own Domain Invariants**: Keep only repository-specific rules under `.agents/rules/` (e.g. `compiler.md`, `engine.md`, `ui-styling.md`, `testing.md`).

Minimal bundled templates under `./resources/`:

- `AGENTS.md` baseline: [lean-agents-template.md](./resources/lean-agents-template.md)
- `.npmrc` baseline: [npmrc-template](./resources/npmrc-template)
- `.github/workflows/ci.yml` baseline: [ci-workflow-template.yml](./resources/ci-workflow-template.yml)

---

## 2. Human-Agent Shared `package.json` Scripts

Humans and agents share one standard script set without duplicate `agent:*` wrappers:

- `typecheck` (TS projects): `tsc -b --pretty false`
- `lint` / `lint:fix`:
  - JS projects: `oxlint --deny-warnings .` / `oxlint --fix .`
  - TS type-aware projects: `oxlint --type-aware --deny-warnings` / `oxlint --type-aware --fix`
- `format` / `format:check`: `prettier --write .` / `prettier --check .` (replace directly with standalone `oxfmt` once `oxfmt >= 1.0.0` passes cooldown)
- `build`: `vite build` (or explicit linear build; omit for zero-build direct-deploy ESM projects)
- `test` / `test:unit` / `test:e2e`:
  - Vanilla JS projects: `node --test ...` (direct Playwright Chromium for `test:e2e`)
  - TS/React projects: `vitest run` (append `-- --reporter=tap-flat --no-color` when compact output is desired)
- `test:setup`: `playwright install chromium` (explicit install under `ignore-scripts=true`)
- `verify`: `npm run typecheck && npm run lint && npm run format:check && npm run build && npm test` (omit `typecheck`/`build` when not applicable)

Avoid pinning `knip` or `wrangler` in `devDependencies`; invoke on demand via `npx`.

---

## 3. Supply-Chain, Cooldown & Minimal-Maintenance Checklist

- Standardize on `fnm` + Node.js Active LTS + bundled `npm` rather than adding `pnpm` or meta-wrapper CLIs (`vite-plus`) in single-package projects; reserve `vite-plus` strictly for multi-package monorepos that require task caching and `tsdown`.
- Enforce `.npmrc` defaults (`audit=false`, `engine-strict=true`, `fund=false`, `ignore-scripts=true`, `install-strategy=linked`, `min-release-age=7`, `save-exact=true`, `strict-peer-deps=true`); use project-level `ignore-scripts=false` + `allowScripts` allowlist only when audited native builds are required (and leverage `npm 12` default-off `allowScripts` once Node.js 27 enters LTS).
- Omit root `engines.node` unless project scripts require unflagged native `.ts` execution (`>=22.18.0`).
- Batch toolchain updates quarterly or semi-annually with a 7-14 day cooldown (enforced at the 7-day floor by `min-release-age=7`); prioritize runtime CVEs via `npm audit --omit=dev`, overriding selectively with `--min-release-age-exclude=<pkg>` or `--min-release-age=0` for newly published fixes.
- Keep Oxlint, Prettier (or standalone `oxfmt` once `>= 1.0.0`), Vite, Vitest, and TypeScript modular without ESLint-only plugin lock-in, hidden compiler rewrites, custom LSP scripts, or generated route trees.
- Validate `.github/workflows/*.yml` locally with `actionlint` (`0` errors/warnings) before staging.
