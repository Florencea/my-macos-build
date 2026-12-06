---
trigger: glob
globs: "**/*.tsx, **/*.jsx, **/*.html, **/*.css"
description: Web Platform Baseline priority, scoped React/Tailwind and framework-free Modern CSS rules, and direct Playwright browser testing invariants.
---

# Web UI, Styling & Browser Testing Guardrails

## 1. Web Platform Baseline First (`modern-web-guidance`)

- Before adding UI libraries, polyfills, or custom JS for overlays (`<dialog>`, `[popover]`), form validation states (`:user-invalid`), modern CSS layouts, view transitions, or ARIA patterns, query `npx modern-web-guidance search "<query>"` and `retrieve "<id>"`.
- Prefer native Baseline browser primitives directly; only load polyfills via runtime feature detection and dynamic `import()` when older targets strictly require them.
- For server-rendered Go HTML templates (e.g. zero-JS Bootstrap CSS projects), follow `modern-go-stack` and project-local `.agents/rules/` instead of client-side SPA/React conventions.

---

## 2. Explicit UI & Routing Architecture

- **Framework-Free Vanilla JS UI**: Construct DOM safely with native DOM APIs (forbid `innerHTML` with untrusted strings), semantic HTML (`<dialog>`, `[popover]`, `<progress>`, `<output>`, `<dl>`), and layered Modern CSS (`@layer`, `:root` custom properties, `color-mix()`, CSS Nesting, `@container`, `@starting-style`).
- **React & Client Routing (Only When Project Uses React)**: Do not enable React Compiler (`compiler: true`) or file-based auto-generated route trees (`routeTree.gen.ts`). Declare routes explicitly in source code and validate search parameters with Zod. Pass `ref` directly as a prop (forbid `React.forwardRef` and `React.FC`). Compute derived state during render instead of syncing local state in `useEffect`. For static prerendering with React 19, use `react-dom/static` `prerender` rather than legacy `renderToString`.

---

## 3. Minimal Styling Contract & Verification

- **Tailwind v4 `@theme` SSOT (Only When Project Uses Tailwind)**: Define design tokens centrally via `@import "tailwindcss";` and `@theme { ... }`. Avoid hardcoded hex/rgb values outside `@theme` and static inline `style={{ ... }}`. Compose conditional classes via `clsx` with mutually exclusive branches rather than `tailwind-merge`. Rely on `prettier-plugin-tailwindcss` (or `oxfmt` built-in sorting once `oxfmt >= 1.0`) for deterministic utility sorting; never introduce custom `tailwindcss-language-server` lint scripts.
- **Direct Playwright Verification**: Use headless **Playwright** Chromium driven directly by `node:test` (vanilla JS projects) or Vitest (`environment: "node"` with `globalSetup`), installed explicitly via `npm run test:setup`. Verify changes with standard `npm run` commands (`lint`, `format:check`, `typecheck`, `test`, `build`).
