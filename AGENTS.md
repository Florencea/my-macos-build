# Agent Guidelines & Repository Workflow Rules

Repository layout, verification gate, and delivery rules for `my-macos-build` (macOS Bash 3.2 + Fish + Go + fnm + npm). Global principles, CLI priorities, formatting, and communication rules come from `common-modern-tools` and `macos-modern-tools`.

## 1. Repository Architecture

- `cli/*.sh`: Single-file macOS Bash 3.2 CLI helpers, symlinked to `~/.local/bin/<cmd>`.
- `configs/`: Fish primary shell (`fish/`), minimal `zsh/` and `bash/` profiles, global Git hooks (`git/hooks/*.sh`), and app/extension backups.
- `plugins/`: Antigravity plugin bundles, deployed to `~/.gemini/config/plugins/`.
- `scripts/install.sh`: Idempotent local-repo macOS Bash 3.2 installer (`--sync` syncs dotfiles, plugins, and CLI symlinks without `sudo`/Homebrew).
- `scripts/verify.sh`: Unified verification gate (`--check-sync` also checks local deployment drift).
- `scripts/bump-edge-ua.sh`: Repo-local script to bump Android Edge UA version in `README.md`, commit, and push.
- `.agents/rules/`: Glob-triggered domain rules (`cli-scripts.md`, `shell-configs.md`, `skills-authoring.md`).

## 2. Git Delivery & Verification Protocol

- **No AI Commits or Pushes**: `~/.config/git/hooks/pre-commit` and `pre-push` reject operations when `ANTIGRAVITY_AGENT=1`. Never run `git commit` or `git push`. Stage verified files with `git add <files>` and output `git commit -m "type(scope): summary"` for manual execution.
- **Formatting**: Format edited Bash/Zsh with `shfmt -i 2 -ci -w <files>` and Fish with `fish_indent -w <files>`.
- **Verification & Sync**: Run `./scripts/verify.sh` after edits. After modifying `plugins/`, `configs/`, or `cli/`, run `./scripts/install.sh --sync && ./scripts/verify.sh --check-sync`.
