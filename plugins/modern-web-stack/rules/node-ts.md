---
trigger: glob
globs: "**/*.ts, **/*.mts, **/*.cts, **/*.js, **/*.mjs, **/*.cjs, **/package.json, **/tsconfig*.json, **/vite.config.*, **/.npmrc, **/.oxlintrc.json, **/oxlint.config.*"
description: Supply-chain .npmrc and cooldown governance, staged Oxlint/Prettier to Vite+ convergence toolchain, pure ESM, and zero-suppression invariants.
---

# Node.js, TypeScript & npm Guardrails

## 1. Supply-Chain & Cooldown Governance

- **Strict `.npmrc` Policy**: Default to `audit=false`, `engine-strict=true`, `fund=false`, `ignore-scripts=true`, `install-strategy=linked`, `min-release-age=7`, `save-exact=true`, and `strict-peer-deps=true`. Install browser binaries via explicit scripts (such as `npm run test:setup`).
- **Native Module Exception (`allowScripts`)**: Only when a project requires specific native build scripts (e.g. desktop packaging), switch the project `.npmrc` to `ignore-scripts=false` and enforce a default-deny allowlist in `package.json` `"allowScripts"` permitting only audited exact package versions.
- **UX-First Dependency Cooldown**: Enforce a 7-day release floor in `.npmrc` (`min-release-age=7`) and batch toolchain dependency upgrades quarterly or semi-annually with a 7-14 day cooldown window. Patch immediately only for confirmed runtime CVEs (`npm audit --omit=dev`) or build security vulnerabilities; when a fix was published within 7 days, override selectively via `--min-release-age-exclude=<pkg>` or `--min-release-age=0` (or exempt audited first-party scopes via `min-release-age-exclude[]=@scope/*`) instead of removing `min-release-age=7`. Keep `knip` out of `devDependencies` and invoke `npx knip` on demand.
- **Node Engine Floor**: Omit root `engines.node` in `package.json` by default so `.npmrc` `engine-strict=true` enforces installed packages' declared `engines` ranges directly. Set a minimal floor (e.g. `>=22.18.0`) only when project scripts rely on unflagged native `.ts` execution.

---

## 2. Staged Transparent Toolchain & Convergence Readiness

- **Phase 1 (Current, while `oxfmt < 1.0`)**: Use `npm` (`npm ci`, `npm run`, `npm pkg get/set/delete/fix`), standard TypeScript (`tsc -b --pretty false`), Vite, Vitest or `node:test`, **Oxlint** (`.oxlintrc.json` for JS; `oxlint.config.ts` with `oxlint-tsgolint` `--type-aware` for TS; enforce `--deny-warnings`, `reportUnusedDisableDirectives: "error"`, `respectEslintDisableDirectives: false`), and **Prettier**. Keep configurations aligned with native Oxc categories without ESLint-only plugin lock-in so future convergence stays low-friction. When maintaining legacy ESLint repositories, follow their existing ESLint setup unless migration is explicitly requested.
- **Phase 2 (Convergence Gate: `oxfmt >= 1.0.0` stable + 7-14 day cooldown)**: Once `oxfmt` reaches `1.0` stability and passes the cooldown window, frontend projects may converge onto **`vite-plus` (`vp`)** (`vp check`, `vp fmt`, `vp lint`, `vp test`, `vp build`) while keeping standard `package.json` scripts as the human-agent contract and keeping strict `.npmrc` governance intact. Do not adopt `0.x` formatters/compilers in production toolchains before `1.0` stability, and do not introduce hidden AST rewrites.
- **Shared Human-Agent Scripts**: Maintain one standard set of `npm run` scripts (`typecheck`, `lint`, `format:check`, `build`, `test`, `verify`) shared by humans and agents. Forbid duplicate `agent:*` script tracks; append `-- --reporter=tap-flat --no-color` ad hoc when compact test output is needed.

---

## 3. Pure ESM, Native APIs & Boundary Safety

- **Pure ESM & Built-Ins**: Require `"type": "module"`, forbid CommonJS (`require`, `module.exports`, `__dirname`), prefix built-ins with `node:`, and use `import.meta.dirname`. Prefer Node.js built-ins (`fetch`, `node:util`, `node:sqlite`, `node:test`, `crypto.randomUUID()`, `structuredClone()`) over utility packages.
- **Zero Suppression & Explicit Boundaries**: Prohibit `@ts-ignore`, `@ts-expect-error`, `@ts-nocheck`, `oxlint-disable`, `eslint-disable`, and double casts (`as unknown as T`). Validate untrusted external data (`JSON.parse`, API responses, configs, `process.env`) via Zod `safeParse` (`z.infer<typeof Schema>`) or explicit zero-dependency contract validators (`safeParse*`) in zero-dependency projects. Invoke subprocesses via `execFileSync`/`spawnSync` with argument arrays (`{ shell: false }`).
- **Evidence Gate**: Verify upstream APIs via `node_modules/<pkg>/**/*.d.ts`, `npx oxlint --help`, or two-stage `llms.txt` lookups listed in `common-toolchain/references/docs-matrix.md`.
