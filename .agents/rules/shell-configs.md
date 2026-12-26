---
trigger: glob
globs: "configs/fish/**, configs/bash/*, configs/zsh/*, configs/git/hooks/*, configs/npm/*, scripts/install.sh, scripts/verify.sh"
description: Rules for Fish primary shell, minimal Bash/Zsh profiles, Git hooks, npmrc SSOT, and local macOS installer idempotency.
---

# Shell Configuration & macOS Installer Rules

- **Fish Primary Shell (`configs/fish/`)**: `config.fish` (interactive guard, greeting disabled, `nr`/`la`/`ll` abbrs), `conf.d/00-paths.fish` (Homebrew, `~/.local/bin`), `conf.d/fnm.fish` (interactive `fnm env --use-on-cd`; non-interactive static `fnm/aliases/default/bin`), `functions/`, and `completions/*.fish`.
- **Minimal Bash/Zsh Profiles (`configs/bash/`, `configs/zsh/`)**: Keep lean without third-party plugins. In `configs/zsh/zshenv` (loaded by non-interactive `zsh -c`), expose Homebrew, `~/.local/bin`, and static `$HOME/.local/share/fnm/aliases/default/bin` without invoking `fnm env` (preventing `fnm_multishells` directory leaks). Run `fnm env --use-on-cd` only in interactive `zshrc`.
- **Local-Repo Installer (`scripts/install.sh`)**: Runs strictly from a local `my-macos-build` checkout; dynamically discovers `configs/git/hooks/*.sh`, `configs/fish/{conf.d,functions,completions}/*.fish`, `plugins/*/plugin.json`, and `cli/*.sh`, reads `.npmrc` defaults from `configs/npm/npmrc`, and prunes stale managed plugins (`repository == "https://github.com/Florencea/my-macos-build"`). Keep all operations idempotent; `--sync` must run without `sudo` or Homebrew.
