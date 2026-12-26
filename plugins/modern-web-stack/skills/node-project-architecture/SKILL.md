---
name: node-project-architecture
description: Lean Node.js/Web workspace blueprint, modular rules, shared npm scripts, strict .npmrc, and CI templates. Use when scaffolding or trimming AGENTS.md.
compatibility: Node.js (Active LTS), fnm, npm, Vite, Vitest, node:test, Playwright, Oxlint, Prettier, Antigravity
---

# Node.js & Web Workspace Architecture Baseline

Minimal, transparent workspace conventions that stay human-maintainable without an AI agent. Universal coding and supply-chain guardrails come from `common-modern-tools` and `modern-web-stack` rules.

## 1. Modular Documentation & Templates

Keep root `AGENTS.md` under 3 KB and place repository-specific domain invariants in glob-triggered `.agents/rules/` (e.g. `compiler.md`, `engine.md`, `ui-styling.md`, `testing.md`).

Bundled templates under `./resources/`:

- `AGENTS.md` baseline: [lean-agents-template.md](./resources/lean-agents-template.md)
- `.npmrc` canonical baseline: [npmrc-template](./resources/npmrc-template)
- `.github/workflows/ci.yml` baseline: [ci-workflow-template.yml](./resources/ci-workflow-template.yml)

---

## 2. Human-Agent Shared `package.json` Scripts

Humans and agents share one standard script set without `agent:*` wrappers:

- `typecheck` (TS): `tsc -b --pretty false`
- `lint` / `lint:fix`:
  - JS: `oxlint --deny-warnings .` / `oxlint --fix .`
  - TS type-aware: `oxlint --type-aware --deny-warnings` / `oxlint --type-aware --fix`
- `format` / `format:check`: `prettier --write .` / `prettier --check .` (evaluate standalone `oxfmt` only after `>= 1.0.0` passes cooldown)
- `build`: `vite build` (omit for zero-build direct-deploy ESM projects)
- `test` / `test:unit` / `test:e2e`:
  - Vanilla JS: `node --test ...` (direct Playwright Chromium for `test:e2e`)
  - TS/React: `vitest run` (append `-- --reporter=tap-flat --no-color` ad hoc when compact output is desired)
- `test:setup`: `playwright install chromium` (explicit install under `ignore-scripts=true`)
- `verify`: `npm run typecheck && npm run lint && npm run format:check && npm run build && npm test` (omit inapplicable steps)

Keep `knip` and `wrangler` out of `devDependencies`; invoke on demand via `npx`.

---

## 3. Scaffolding Checklist

- Copy `./resources/npmrc-template` into the project root (or set project `ignore-scripts=false` + `"allowScripts"` allowlist only for audited native builds).
- Omit root `engines.node` unless scripts require unflagged native `.ts` execution (`>=22.18.0`).
- Validate `.github/workflows/*.yml` locally with `actionlint` (`0` errors/warnings) before staging.
