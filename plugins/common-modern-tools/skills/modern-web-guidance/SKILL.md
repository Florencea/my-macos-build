---
name: modern-web-guidance
description: Chrome Web Standards Baseline CLI gateway (HTML5, CSS, Web APIs, ARIA, legacy scan). Query before building client UI.
compatibility: Node.js (Active LTS), npm, Modern Browsers
---

# Chrome Modern Web Guidance (CLI Gateway)

Resolve HTML5 semantics, Modern CSS, Web APIs, ARIA, and Baseline compatibility on demand via `GoogleChrome/modern-web-guidance`.

## Trigger Scope

- **Use for**: native overlays (`<dialog>`, `[popover]`), CSS layouts (`anchor()`, `@container`, Subgrid), transitions/animations (View Transitions, `@starting-style`, scroll-driven), forms (`:user-invalid`, `commandfor`), ARIA/focus/Core Web Vitals, and modern browser APIs.
- **Skip for**: backend/CLI/CI logic and framework-only state or routing.

## On-Demand Resolution

1. **Search** with 2-4 concrete platform words (omit framework/domain terms, e.g. `"confirm dialog modal"`):
   ```sh
   npx modern-web-guidance search "<query>"
   ```
   If empty, rephrase once with alternate platform terms before falling back.
2. **Retrieve** by exact returned ID:
   ```sh
   npx modern-web-guidance retrieve "<id>"
   ```
   If output exceeds 9.5 KB, the CLI writes `/tmp/mwg-guide-*.md`; read that file with `read_file`.
3. **Baseline Governance**:
   - **Widely Available**: use native primitives directly; forbid polyfills, heavy UI wrappers, or custom JS measurement hacks.
   - **Newly Available**: load required polyfills strictly via runtime feature detection + dynamic `import()` (never static bundle imports).

## Legacy Audit (Explicit Request Only)

```sh
npx modern-web-guidance legacy-scan [path] --json
```

Filter findings against each guide's `keepWhen`/`dropWhen`, then retrieve target guides before refactoring.
