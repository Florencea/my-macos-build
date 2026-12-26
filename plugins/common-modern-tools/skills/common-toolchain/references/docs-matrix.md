# Verified External Documentation Lookup Matrix

Check local ground truth first (`<tool> --help`, `node_modules/<pkg>/**/*.d.ts`). For external docs, run Stage 1 (`llms.txt` via `curl -fsSL`) before fetching the targeted page.

## Web & Node.js Stack

- **Node.js**: `node --help` / `npm help <cmd>` | `curl -fsSL https://nodejs.org/llms.txt | head -n 120` -> `https://nodejs.org/docs/latest/api/<module>.md`
- **TypeScript**: `npx tsc --help` / `node_modules/typescript/lib/*.d.ts` | `https://www.typescriptlang.org/docs/handbook/<topic>.html`
- **Oxlint**: `npx oxlint --help` | `curl -fsSL https://oxc.rs/llms.txt | head -n 120` -> `/docs/guide/usage/linter/...`
- **Prettier**: `npx prettier --help` | `curl -fsSL https://prettier.io/llms.txt | head -n 120` -> `https://prettier.io/docs/options`
- **Vite**: `npx vite --help` / `node_modules/vite/**/*.d.ts` | `curl -fsSL https://vite.dev/llms.txt | head -n 120` -> targeted `.md`
- **Vitest**: `npx vitest --help` / `node_modules/vitest/**/*.d.ts` | `curl -fsSL https://vitest.dev/llms.txt | head -n 120` -> targeted `.md`
- **Playwright**: `npx playwright --help` / `node_modules/playwright/index.d.ts` | `https://playwright.dev/docs/api/class-playwright`
- **React**: `node_modules/@types/react/**/*.d.ts` | `curl -fsSL https://react.dev/llms.txt | head -n 120` -> `https://react.dev/<path>.md`
- **Tailwind CSS**: local `@theme` CSS definitions | `https://tailwindcss.com/docs/<topic>`
- **Zod**: `node_modules/zod/**/*.d.ts` | `curl -fsSL https://zod.dev/llms.txt | head -n 120` -> `https://zod.dev/api`
- **TanStack Router**: `node_modules/@tanstack/react-router/**/*.d.ts` | `curl -fsSL https://tanstack.com/router/latest/llms.txt | head -n 120` -> `https://tanstack.com/router/latest/docs/<path>.md`
- **Web Platform (Baseline)**: `npx modern-web-guidance search "<query>"` -> `npx modern-web-guidance retrieve "<id>"`
- **Antigravity**: — | `curl -fsSL https://antigravity.google/llms.txt | head -n 120` -> `/docs/<topic>`

## Core CLI Tools

- **ast-grep**: `ast-grep --help` | `curl -fsSL https://ast-grep.github.io/llms.txt | head -n 120`
- **actionlint**: `actionlint -help` | `https://raw.githubusercontent.com/rhysd/actionlint/main/docs/usage.md`
- **shellcheck**: `shellcheck --help` | `https://www.shellcheck.net/wiki/`
- **shfmt**: `shfmt --help` | `https://github.com/mvdan/sh`
- **fish**: `fish --help` / `fish_indent --help` | `https://fishshell.com/docs/current/`
- **fnm**: `fnm --help` | `https://github.com/Schniz/fnm`
- **ripgrep**: `rg --help` | `https://raw.githubusercontent.com/BurntSushi/ripgrep/master/GUIDE.md`
- **fd**: `fd --help` | `https://github.com/sharkdp/fd`
- **jq**: `jq --help` | `https://jqlang.github.io/jq/manual/`
- **FFmpeg / FFprobe**: `ffmpeg -h full` / `ffprobe -h` | `https://ffmpeg.org/ffmpeg.html`
- **gifski**: `gifski --help` | `https://github.com/ImageOptim/gifski`
- **yt-dlp**: `yt-dlp --help` | `https://github.com/yt-dlp/yt-dlp#usage-and-options`
