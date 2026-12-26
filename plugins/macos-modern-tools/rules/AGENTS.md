# macOS Darwin Runtime Guardrails

- **Prohibited Commands**: Never invoke `sed`, `eval`, or `gh`. Use `edit_file` for edits and local `git` directly.
- **BSD vs GNU Traps**: BSD `readlink` lacks `-f` (use `realpath <file>`); bare `mktemp` fails (use `mktemp -t prefix.XXXXXX`); `stat` uses `-f "%z"` (never `-c`); `date` lacks `-d` (use `node -e`); `xargs` lacks `-r` (use `fd -X` or `while IFS= read -r`); `grep` lacks `-P` (use `rg`).
- **Darwin Telemetry (No `/proc` or `ss`)**: Use `sysctl -n hw.ncpu`, `sysctl -n hw.memsize`, `vm_stat`, `sw_vers`, and `lsof -nP -iTCP:<PORT> -sTCP:LISTEN`.
- **Filesystem Safety**: Assert non-empty targets before recursive deletion (`rm -rf "${TARGET_DIR:?}"/*`). On APFS case-insensitive volumes, perform case-only renames via `git mv -f a.ts A.ts` or a temporary rename hop.
