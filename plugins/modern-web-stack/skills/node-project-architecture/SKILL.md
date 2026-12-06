---
name: node-project-architecture
description: Lean workspace blueprint, modular .agents/rules splitting, human-agent shared npm scripts, strict .npmrc and cooldown governance, and GitHub Actions CI baseline for Node.js and Web projects. Use when scaffolding projects or trimming bloated AGENTS.md.
compatibility: Node.js (Active LTS), fnm, npm, Vite, Vitest, node:test, Playwright, Oxlint, Prettier, Vite+ (Phase 2), Antigravity
---

# Node.js & Web Workspace Architecture Baseline

Minimal, transparent workspace conventions that stay human-maintainable without an AI agent.

## 1. Modular Documentation & Rules Splitting

Replace monolithic root `AGENTS.md` files with a concise root overview (< 3 KB) plus glob-triggered `.agents/rules/` and on-demand `.agents/skills/`:

- **Global Plugins Own Universal Invariants**: `common-modern-tools` (selection principles, human-agent collaboration, CLI, CI), `macos-modern-tools` (Darwin/Bash 3.2), `modern-web-stack` (`.npmrc`, cooldown governance, Oxlint/Prettier -> Vite+ staged JS/TS/UI guardrails), and `modern-go-stack` (Go backend invariants).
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
- `format` / `format:check`: `prettier --write .` / `prettier --check .`
- `build`: `vite build` (or explicit linear build; omit for zero-build direct-deploy ESM projects)
- `test` / `test:unit` / `test:e2e`:
  - Vanilla JS projects: `node --test ...` (direct Playwright Chromium for `test:e2e`)
  - TS/React projects: `vitest run` (append `-- --reporter=tap-flat --no-color` when compact output is desired)
- `test:setup`: `playwright install chromium` (explicit install under `ignore-scripts=true`)
- `verify`: `npm run typecheck && npm run lint && npm run format:check && npm run build && npm test` (omit `typecheck`/`build` when not applicable)

When a project converges onto `vite-plus` (`vp`) after `oxfmt >= 1.0.0`, keep the same standard `package.json` script names delegating to `vp ...`. Avoid pinning `knip` or `wrangler` in `devDependencies`; invoke on demand via `npx`.

---

## 3. Supply-Chain, Cooldown & Convergence Checklist

- Enforce `.npmrc` defaults (`audit=false`, `engine-strict=true`, `fund=false`, `ignore-scripts=true`, `install-strategy=linked`, `min-release-age=7`, `save-exact=true`, `strict-peer-deps=true`); use project-level `ignore-scripts=false` + `allowScripts` allowlist only when audited native builds are required.
- Omit root `engines.node` unless project scripts require unflagged native `.ts` execution (`>=22.18.0`).
- Batch toolchain updates quarterly or semi-annually with a 7-14 day cooldown (enforced at the 7-day floor by `min-release-age=7`); prioritize runtime CVEs via `npm audit --omit=dev`, overriding selectively with `--min-release-age-exclude=<pkg>` or `--min-release-age=0` for newly published fixes.
- Keep Oxlint, Prettier, Vite, Vitest, and TypeScript configured cleanly without ESLint-only plugin lock-in, hidden compiler rewrites, custom LSP scripts, or generated route trees; treat `oxfmt >= 1.0.0` (post-cooldown) as the convergence gate for adopting `vite-plus` (`vp`).
- Validate `.github/workflows/*.yml` locally with `actionlint` (`0` errors/warnings) before staging.
