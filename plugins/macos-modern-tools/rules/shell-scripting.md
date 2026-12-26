---
trigger: glob
globs: "**/*.sh, **/*.bash, **/*.zsh, **/*.fish, **/bashrc, **/bash_profile, **/zshrc, **/zprofile, **/zshenv"
description: macOS Bash 3.2 portability, Fish formatting/PATH, Zsh nullglob, and Darwin script verification guardrails.
---

# macOS Shell Scripting Guardrails

- **Bash 3.2 Portability**: macOS ships `/bin/bash` 3.2. Avoid Bash 4+ features (`readarray`, `mapfile`, `declare -A`, `${var,,}`, `|&`, `&>>`). Guard array expansions under `set -u` (`if [[ ${#arr[@]} -gt 0 ]]`), use `shopt -s nullglob` with `while IFS= read -r`, avoid `cmd | grep -q` under `pipefail` (`SC2337`; use process substitution or here-strings), and verify via `bash -n`, `shellcheck`, and `shfmt -i 2 -ci -w`.
- **Fish**: Format with `fish_indent -w`, verify with `fish -n`, and manage PATH with `fish_add_path`.
- **Zsh**: Append `*(N)` nullglob qualifiers (`rm -f *.tmp(N)`), verify with `zsh -n`, and format with `shfmt -i 2 -ci -w`.
- Refer to the `macos-toolchain` skill for APFS `cp -R -c` CoW cloning, Gatekeeper `xattr`, `COPYFILE_DISABLE=1`, and `defaults`/`PlistBuddy`.
