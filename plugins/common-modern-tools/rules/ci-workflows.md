---
trigger: glob
globs: "**/.github/workflows/*.yml, **/.github/workflows/*.yaml, **/.github/actions/**"
description: GitHub Actions exact SemVer pinning, least privilege, concurrency, timeouts, Node.js setup, and local actionlint.
---

# GitHub Actions CI Rules

- **SemVer Pinning**: Pin all actions to exact tags (`@vX.Y.Z`, never `@v1`/`@v7.0`); check via `git ls-remote --tags --refs https://github.com/<owner>/<repo>.git`.
- **Permissions, Concurrency & Timeouts**: Top-level `permissions: contents: read` (GitHub Pages adds `pages: write`, `id-token: write`, `concurrency: { group: pages, cancel-in-progress: false }`), `concurrency` (`group: ${{ github.workflow }}-${{ github.ref }}`, `cancel-in-progress: ${{ github.ref != 'refs/heads/main' }}`) on `push`/`pull_request`, and explicit `timeout-minutes` per job.
- **Cache & Artifacts**: Key custom caches with `${{ runner.os }}-${{ runner.arch }}`; set `retention-days` and `if-no-files-found: ignore` on `upload-artifact`.
- **Node.js & `actionlint`**: Use `actions/setup-node` (`node-version: "lts/*"`, `cache: npm`), `npm ci`, explicit `npm run test:setup` for E2E, and shared `npm run` scripts. Validate locally with `actionlint` (0 issues); never run `actionlint` inside remote YAML.
