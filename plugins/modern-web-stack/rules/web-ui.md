---
trigger: glob
globs: "**/*.tsx, **/*.jsx, **/*.html, **/*.css"
description: Web Platform Baseline priority, vanilla Modern CSS and scoped React/Tailwind rules, and direct Playwright browser testing.
---

# Web UI, Styling & Browser Testing Guardrails

## 1. Web Platform Baseline First (`modern-web-guidance`)

- Before adding UI libraries, polyfills, or custom JS for overlays (`<dialog>`, `[popover]`), form validation (`:user-invalid`), modern CSS layouts, view transitions, or ARIA patterns, query `npx modern-web-guidance search "<query>"` and `retrieve "<id>"`.
- Prefer native Baseline primitives directly; load polyfills only via runtime feature detection and dynamic `import()` when older targets require them.
- For server-rendered Go HTML templates, follow `modern-go-stack` and project-local `.agents/rules/` instead of SPA/React conventions.

## 2. Explicit UI & Routing

- **Vanilla JS UI**: Build DOM via native APIs (forbid `innerHTML` with untrusted strings), semantic HTML (`<dialog>`, `[popover]`, `<progress>`, `<output>`, `<dl>`), and layered Modern CSS (`@layer`, `:root` custom properties, `color-mix()`, CSS Nesting, `@container`, `@starting-style`).
- **React (Only When Used)**: Forbid React Compiler (`compiler: true`), auto-generated route trees (`routeTree.gen.ts`), `React.forwardRef`, and `React.FC`. Declare routes explicitly, validate search params with Zod, pass `ref` as a prop, compute derived state during render instead of `useEffect`, and use `react-dom/static` `prerender` over `renderToString`.

## 3. Styling & Browser Verification

- **Tailwind v4 (Only When Used)**: Centralize tokens in `@import "tailwindcss";` and `@theme { ... }`; avoid raw hex/rgb outside `@theme` and static inline `style={{ ... }}`. Compose conditional classes with `clsx` (mutually exclusive branches, not `tailwind-merge`). Sort classes with `prettier-plugin-tailwindcss`; forbid custom `tailwindcss-language-server` lint scripts.
- **Playwright Verification**: Drive headless Playwright Chromium directly via `node:test` or Vitest (`environment: "node"` + `globalSetup`), installed via `npm run test:setup`.
