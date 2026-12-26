---
trigger: glob
globs: "cli/*.sh"
description: Rules for authoring, linking, and completing macOS Bash 3.2 CLI scripts under cli/*.sh.
---

# macOS Bash 3.2 CLI Script Rules

- **Structure & Permissions**: Start every script with `#!/usr/bin/env bash` and `set -euo pipefail`. Keep executable permissions (`chmod 755 cli/<cmd>.sh`) and standalone single-file design without shared helper libraries.
- **Fail-Fast & Atomic Writes**: Document summary and usage in top header comments; omit `--help` flags and verbose argument validation. Rely on `set -euo pipefail` and underlying binary errors; guard destructive `rm -rf` paths and write output files atomically via `mktemp -t <prefix>.XXXXXX` + `mv -f` when overwriting tracked configs.
- **Symlinks & Fish Completion Parity**: `scripts/install.sh` symlinks `cli/*.sh` to `~/.local/bin/<cmd>` without `.sh` and prunes broken links. Maintain a 1:1 matching completion file at `configs/fish/completions/<cmd>.fish` (enforced by `./scripts/verify.sh`).
