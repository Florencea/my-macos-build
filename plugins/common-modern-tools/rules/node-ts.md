---
trigger: glob
globs: "**/*.ts, **/*.mts, **/*.cts, **/*.tsx, **/*.js, **/*.mjs, **/*.cjs, **/*.jsx, **/package.json, **/tsconfig*.json, **/vite.config.*, **/.npmrc, **/.oxlintrc.json, **/oxlint.config.*"
description: Node LTS + bundled npm .npmrc supply-chain policy, Oxlint/Prettier toolchain, pure ESM, and JS/TS safety.
---

# Node.js, TypeScript & npm Guardrails

- **Strict `.npmrc` & Deps**: Enforce `ignore-scripts=true`, `min-release-age=7`, `save-exact=true`, `engine-strict=true`, `strict-peer-deps=true`, `install-strategy=linked`, `audit=false`, `fund=false`. Install Playwright explicitly (`npm run test:setup`). Override urgent runtime CVE fixes (`npm audit --omit=dev`) with `--min-release-age-exclude=<pkg>` or `--min-release-age=0`. Keep `knip`/`wrangler` out of `devDependencies` (run via `npx`). Omit root `engines.node` unless scripts run unflagged native `.ts` (`>=22.18.0`).
- **Modular Toolchain & Zero Suppression**: Use `fnm` + Node Active LTS + bundled `npm` (`npm ci`, `npm run`, `npm pkg`), **Oxlint** (0 warnings, `reportUnusedDisableDirectives: "error"`, `respectEslintDisableDirectives: false`; `.oxlintrc.json` for JS, `oxlint.config.ts` + `oxlint-tsgolint` `--type-aware` for TS), and **Prettier** (no `0.x` formatters/compilers in production). Prefer zero-build ESM and `node:test` unless TS/Vite/Vitest is needed. Forbid `@ts-ignore`, `@ts-expect-error`, `@ts-nocheck`, `oxlint-disable`, and `eslint-disable`. Append `-- --reporter=tap-flat --no-color` ad hoc for compact Vitest output.
- **Pure ESM & Safety**: Require `"type": "module"`, forbid CJS (`require`, `module.exports`, `__dirname`), use `node:` prefixes and `import.meta.dirname`, and prefer built-ins (`fetch`, `node:test`, `crypto.randomUUID()`, `structuredClone()`). Validate untrusted boundaries explicitly (Zod `safeParse` or zero-dep validators); forbid `as unknown as T`; spawn subprocesses via `execFileSync`/`spawnSync` with arg arrays (`{ shell: false }`).
