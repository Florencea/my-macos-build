# Repository Workflow Rules (`my-macos-build`)

macOS Bash 3.2 + Fish + fnm + npm dotfiles, CLI helpers, and Antigravity plugin repository. Universal rules come from `common-modern-tools`.

## Layout

- `cli/*.sh`: Standalone macOS Bash 3.2 CLI helpers, symlinked to `~/.local/bin/<cmd>`.
- `configs/`: Fish primary shell (`fish/`), minimal `zsh/` and `bash/` profiles, Git hooks (`git/hooks/*.sh`), `npm/npmrc` baseline, and extension backups.
- `plugins/`: Antigravity plugin bundle (`common-modern-tools/`), deployed to `~/.gemini/config/plugins/`.
- `scripts/install.sh`: Idempotent local-repo installer (`--sync` syncs dotfiles, plugins with stale managed-plugin pruning, and CLI symlinks without `sudo`/Homebrew).
- `scripts/verify.sh`: Verification gate (`--check-sync` also checks local deployment drift).
- `scripts/bump-edge-ua.sh`: Repo-local script to bump Android Edge UA version in `README.md`.
- `.agents/rules/`: Glob rules (`cli-scripts.md`, `shell-configs.md`, `skills-authoring.md`).

## Verification & Sync

- Run `./scripts/verify.sh` after edits.
- After modifying `plugins/`, `configs/`, or `cli/`, run `./scripts/install.sh --sync && ./scripts/verify.sh --check-sync`.
