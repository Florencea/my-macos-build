---
trigger: glob
globs: "**/*.sh, **/*.bash, **/*.zsh, **/*.fish, **/bashrc, **/bash_profile, **/zshrc, **/zprofile, **/zshenv"
description: macOS Bash 3.2 portability, Fish/Zsh guardrails, and shell verification.
---

# macOS Shell Scripting Guardrails

- **Bash 3.2**: macOS ships `/bin/bash` 3.2; forbid Bash 4+ (`readarray`, `mapfile`, `declare -A`, `${var,,}`, `|&`, `&>>`). Guard array expansion under `set -u` (`if [[ ${#arr[@]} -gt 0 ]]`), use `shopt -s nullglob` + `while IFS= read -r`, avoid `cmd | grep -q` under `pipefail` (`SC2337`; use process substitution or `<<<`), and verify via `bash -n`, `shellcheck`, `shfmt -i 2 -ci -w`.
- **Fish / Zsh**: Fish uses `fish_indent -w`, `fish -n`, `fish_add_path`. Zsh uses `*(N)` nullglob, `zsh -n`, `shfmt -i 2 -ci -w`.
- See `common-toolchain` skill for APFS `cp -R -c`, `xattr`, `COPYFILE_DISABLE=1`, and `defaults`/`PlistBuddy`.
