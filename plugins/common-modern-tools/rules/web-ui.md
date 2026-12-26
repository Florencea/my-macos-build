---
trigger: glob
globs: "**/*.html, **/*.css, **/*.tsx, **/*.jsx"
description: Web Platform Baseline priority, safe semantic HTML/Modern CSS, and direct Playwright browser testing.
---

# Web UI, Styling & Browser Testing Guardrails

- **Baseline First**: Before adding UI libraries, polyfills, or custom JS for `<dialog>`, `[popover]`, `<details>`, `:user-invalid`, modern CSS (`@layer`, `color-mix()`, `@container`, `@starting-style`), view transitions, or ARIA, consult `modern-web-guidance` (`npx modern-web-guidance search` -> `retrieve`). Use Widely Available primitives directly; gate required polyfills behind runtime feature detection + dynamic `import()`.
- **Safe DOM & Scope**: Forbid untrusted `innerHTML`; prefer semantic HTML (`<dialog>`, `[popover]`, `<details>`, `<progress>`, `<output>`, `<dl>`) and layered Modern CSS. Framework-specific conventions (React 19, Tailwind v4) live in project `.agents/rules/`.
- **Playwright**: Drive headless Playwright Chromium directly via `node:test` or Vitest (`environment: "node"`), installed via `npm run test:setup`.
