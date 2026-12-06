---
trigger: glob
globs: "**/*.ts, **/*.mts, **/*.cts, **/*.js, **/*.mjs, **/*.cjs, **/package.json, **/tsconfig*.json, **/vite.config.*, **/.npmrc, **/.oxlintrc.json, **/oxlint.config.*"
description: Supply-chain .npmrc and cooldown governance, Node LTS + bundled npm + modular Oxc toolchain, pure ESM, and zero-suppression invariants.
---

# Node.js, TypeScript & npm Guardrails

## 1. Supply-Chain & Cooldown Governance

- **Strict `.npmrc` Policy**: Default to `audit=false`, `engine-strict=true`, `fund=false`, `ignore-scripts=true`, `install-strategy=linked`, `min-release-age=7`, `save-exact=true`, and `strict-peer-deps=true`. Install browser binaries via explicit scripts (such as `npm run test:setup`). Once Node.js 27 enters LTS with bundled `npm 12` (where `allowScripts` defaults to off with `npm approve-scripts`), simplify redundant script-blocking overrides accordingly.
- **Native Module Exception (`allowScripts`)**: Only when a project requires specific native build scripts (e.g. desktop packaging), switch the project `.npmrc` to `ignore-scripts=false` and enforce a default-deny allowlist in `package.json` `"allowScripts"` permitting only audited exact package versions.
- **UX-First Dependency Cooldown**: Enforce a 7-day release floor in `.npmrc` (`min-release-age=7`) and batch toolchain dependency upgrades quarterly or semi-annually with a 7-14 day cooldown window. Patch immediately only for confirmed runtime CVEs (`npm audit --omit=dev`) or build security vulnerabilities; when a fix was published within 7 days, override selectively via `--min-release-age-exclude=<pkg>` or `--min-release-age=0` (or exempt audited first-party scopes via `min-release-age-exclude[]=@scope/*`) instead of removing `min-release-age=7`. Keep `knip` out of `devDependencies` and invoke `npx knip` on demand.
- **Node Engine Floor**: Omit root `engines.node` in `package.json` by default so `.npmrc` `engine-strict=true` enforces installed packages' declared `engines` ranges directly. Set a minimal floor (e.g. `>=22.18.0`) only when project scripts rely on unflagged native `.ts` execution.

---

## 2. Minimal Direct Toolchain (Node LTS + Bundled npm + Modular Oxc)

- **Bundled `npm` First (Zero Extra PM Churn)**: Standardize on `fnm` + Node.js Active LTS + bundled `npm` (`npm ci`, `npm run`, `npm pkg get/set/delete/fix`). Avoid introducing separate high-churn package managers (`pnpm` + `packageManager` pins) or meta-wrapper CLIs (`vite-plus` + `overrides` aliasing) in single-package apps; reserve `vite-plus` strictly for multi-package monorepos that require workspace task caching and `tsdown`.
- **Direct Modular Tools**: Use **Oxlint** (`.oxlintrc.json` for JS; `oxlint.config.ts` with `oxlint-tsgolint` `--type-aware` for TS; enforce `--deny-warnings`, `reportUnusedDisableDirectives: "error"`, `respectEslintDisableDirectives: false`), **Prettier** while `oxfmt < 1.0`, and add `TypeScript` (`tsc -b --pretty false`), `Vite`, or `Vitest` only when the workload requires them (otherwise prefer zero-build ESM and `node:test`). Once `oxfmt >= 1.0.0` passes a 7-14 day cooldown, replace `Prettier` (and its sorting plugins) directly with standalone `oxfmt`. When maintaining legacy ESLint repositories, follow their existing setup unless migration is requested. Do not adopt `0.x` formatters/compilers in production toolchains before `1.0` stability, and forbid hidden AST rewrites.
- **Shared Human-Agent Scripts**: Maintain one standard set of `npm run` scripts (`typecheck`, `lint`, `format:check`, `build`, `test`, `verify`) shared by humans and agents. Forbid duplicate `agent:*` script tracks; append `-- --reporter=tap-flat --no-color` ad hoc when compact test output is needed.

---

## 3. Pure ESM, Native APIs & Boundary Safety

- **Pure ESM & Built-Ins**: Require `"type": "module"`, forbid CommonJS (`require`, `module.exports`, `__dirname`), prefix built-ins with `node:`, and use `import.meta.dirname`. Prefer Node.js built-ins (`fetch`, `node:util`, `node:sqlite`, `node:test`, `crypto.randomUUID()`, `structuredClone()`) over utility packages.
- **Zero Suppression & Explicit Boundaries**: Prohibit `@ts-ignore`, `@ts-expect-error`, `@ts-nocheck`, `oxlint-disable`, `eslint-disable`, and double casts (`as unknown as T`). Validate untrusted external data (`JSON.parse`, API responses, configs, `process.env`) via Zod `safeParse` (`z.infer<typeof Schema>`) or explicit zero-dependency contract validators (`safeParse*`) in zero-dependency projects. Invoke subprocesses via `execFileSync`/`spawnSync` with argument arrays (`{ shell: false }`).
- **Evidence Gate**: Verify upstream APIs via `node_modules/<pkg>/**/*.d.ts`, `npx oxlint --help`, or two-stage `llms.txt` lookups listed in `common-toolchain/references/docs-matrix.md`.
