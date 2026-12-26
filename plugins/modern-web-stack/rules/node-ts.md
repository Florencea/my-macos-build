---
trigger: glob
globs: "**/*.ts, **/*.mts, **/*.cts, **/*.js, **/*.mjs, **/*.cjs, **/package.json, **/tsconfig*.json, **/vite.config.*, **/.npmrc, **/.oxlintrc.json, **/oxlint.config.*"
description: Node LTS + bundled npm supply-chain .npmrc rules, modular Oxc/Prettier toolchain, pure ESM, and JS/TS boundary safety.
---

# Node.js, TypeScript & npm Guardrails

## 1. Supply-Chain & Cooldown Governance

- **Strict `.npmrc` Policy**: Enforce `ignore-scripts=true`, `min-release-age=7`, `save-exact=true`, `engine-strict=true`, `strict-peer-deps=true`, `install-strategy=linked`, `audit=false`, `fund=false` (canonical template in `node-project-architecture/resources/npmrc-template`). Install browser binaries explicitly (e.g. `npm run test:setup`).
- **Native Builds & CVE Overrides**: Only when audited native build scripts are required, set project `.npmrc` to `ignore-scripts=false` with a default-deny `"allowScripts"` allowlist of exact package versions in `package.json`. For newly published runtime CVE fixes (`npm audit --omit=dev`), override selectively via `--min-release-age-exclude=<pkg>` or `--min-release-age=0` instead of removing `min-release-age=7`.
- **Lean Dependencies & `engines.node`**: Keep `knip` out of `devDependencies` (run `npx knip` on demand). Omit root `engines.node` unless scripts rely on unflagged native `.ts` execution (`>=22.18.0`).

## 2. Direct Modular Toolchain

- **Bundled `npm` First**: Standardize on `fnm` + Node.js Active LTS + bundled `npm` (`npm ci`, `npm run`, `npm pkg`). Avoid adding `pnpm` or `vite-plus` in single-package apps; reserve `vite-plus` for multi-package monorepos requiring task caching and `tsdown`.
- **Direct Modular Tools**: Use **Oxlint** (`.oxlintrc.json` for JS; `oxlint.config.ts` + `oxlint-tsgolint` `--type-aware` for TS; enforce `--deny-warnings`, `reportUnusedDisableDirectives: "error"`, `respectEslintDisableDirectives: false`) and **Prettier** (do not adopt `0.x` formatters/compilers in production toolchains before `1.0` stability). Add `TypeScript` (`tsc -b --pretty false`), `Vite`, or `Vitest` only when needed; otherwise prefer zero-build ESM and `node:test`. Follow existing ESLint setups in legacy repos unless migration is requested.
- **Shared Scripts**: Maintain one `npm run` script set (`typecheck`, `lint`, `format:check`, `build`, `test`, `verify`); append `-- --reporter=tap-flat --no-color` ad hoc when compact test output is needed.

## 3. Pure ESM & Runtime Safety

- Require `"type": "module"`, forbid CommonJS (`require`, `module.exports`, `__dirname`), prefix built-ins with `node:`, and use `import.meta.dirname`. Prefer built-ins (`fetch`, `node:util`, `node:sqlite`, `node:test`, `crypto.randomUUID()`, `structuredClone()`).
- Forbid double casts (`as unknown as T`). Invoke subprocesses via `execFileSync`/`spawnSync` with argument arrays (`{ shell: false }`).
