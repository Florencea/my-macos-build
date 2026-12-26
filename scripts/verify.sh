#!/usr/bin/env bash
# Deterministic verification gate for my-macos-build
# Usage: ./scripts/verify.sh [--check-sync]
set -euo pipefail

CHECK_SYNC=false
case "${1:-}" in
  "") ;;
  --check-sync)
    CHECK_SYNC=true
    ;;
  *)
    printf "Usage: %s [--check-sync]\n" "$0" >&2
    exit 2
    ;;
esac

REPO_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
cd "$REPO_DIR"

shopt -s nullglob
BASH_FILES=(scripts/*.sh cli/*.sh configs/bash/* configs/git/hooks/*.sh)
SHELLCHECK_FILES=(scripts/*.sh cli/*.sh configs/git/hooks/*.sh)
ZSH_FILES=(configs/zsh/*)
SHFMT_FILES=("${BASH_FILES[@]}" "${ZSH_FILES[@]}")
shopt -u nullglob

# 1. Shell syntax, static analysis, and formatting
bash -n "${BASH_FILES[@]}"
zsh -n "${ZSH_FILES[@]}"
shellcheck "${SHELLCHECK_FILES[@]}"
shfmt -i 2 -ci -d "${SHFMT_FILES[@]}"

# 2. Fish syntax and formatting
FISH_FILES=()
while IFS= read -r f; do
  [[ -n "$f" ]] && FISH_FILES+=("$f")
done < <(fd -e fish . configs/fish | sort)

if [[ ${#FISH_FILES[@]} -gt 0 ]]; then
  fish -n "${FISH_FILES[@]}"
  fish_indent --check "${FISH_FILES[@]}"
fi

# 3. Antigravity plugin manifests, rules, and SKILL.md frontmatter
for manifest in plugins/*/plugin.json; do
  plugin_dir="$(dirname "$manifest")"
  plugin_name="$(basename "$plugin_dir")"

  jq -e --arg dir "$plugin_name" '
    type == "object" and
    (keys - ["name","description","logo","suggestedPrompts","displayName","version","author","homepage","repository","disabled"] | length) == 0 and
    .name == $dir and
    (.description | type == "string" and length > 0) and
    ((.suggestedPrompts // []) | type == "array" and length <= 3)
  ' "$manifest" >/dev/null || {
    printf "Error: invalid plugin manifest: %s\n" "$manifest" >&2
    exit 1
  }

  agents_rule="$plugin_dir/rules/AGENTS.md"
  if [[ -f "$agents_rule" ]]; then
    first_line="$(head -n 1 "$agents_rule")"
    if [[ "$first_line" == "---" ]]; then
      printf "Error: plugin rules/AGENTS.md must not contain YAML frontmatter: %s\n" "$agents_rule" >&2
      exit 1
    fi
    rule_bytes="$(stat -f "%z" "$agents_rule")"
    if ((rule_bytes > 8192)); then
      printf "Error: plugin rules/AGENTS.md exceeds 8 KB (%s bytes): %s\n" "$rule_bytes" "$agents_rule" >&2
      exit 1
    fi
  fi

  shopt -s nullglob
  for glob_rule in "$plugin_dir"/rules/*.md; do
    [[ "$(basename "$glob_rule")" == "AGENTS.md" ]] && continue
    awk '
      NR == 1 {
        if ($0 != "---") exit 1
        in_fm = 1
        next
      }
      in_fm && $0 == "---" {
        in_fm = 0
        closed = 1
        exit 0
      }
      in_fm {
        if ($0 ~ /^trigger:[[:space:]]*glob[[:space:]]*$/) has_trigger = 1
        if ($0 ~ /^globs:[[:space:]]*.+/) has_globs = 1
        if ($0 ~ /^description:[[:space:]]*.+/) has_desc = 1
      }
      END {
        if (!closed || !has_trigger || !has_globs || !has_desc) exit 1
      }
    ' "$glob_rule" || {
      printf "Error: invalid glob rule frontmatter: %s\n" "$glob_rule" >&2
      exit 1
    }
  done
  shopt -u nullglob
done

for skill_md in plugins/*/skills/*/SKILL.md; do
  skill_name="$(basename "$(dirname "$skill_md")")"
  awk -v expected="$skill_name" '
    NR == 1 {
      if ($0 != "---") exit 1
      in_fm = 1
      next
    }
    in_fm && $0 == "---" {
      in_fm = 0
      closed = 1
      exit 0
    }
    in_fm {
      if ($0 ~ /^name:[[:space:]]*/) {
        val = $0
        sub(/^name:[[:space:]]*/, "", val)
        if (val == expected) has_name = 1
      }
      if ($0 ~ /^description:[[:space:]]*.+/) has_desc = 1
      if ($0 ~ /^trigger:[[:space:]]*/) has_trigger = 1
    }
    END {
      if (!closed || !has_name || !has_desc || has_trigger) exit 1
    }
  ' "$skill_md" || {
    printf "Error: invalid SKILL.md frontmatter: %s\n" "$skill_md" >&2
    exit 1
  }
done

# 4. cli/*.sh <-> configs/fish/completions/*.fish 1:1 parity
for script in cli/*.sh; do
  cmd="$(basename "$script" .sh)"
  if [[ ! -x "$script" ]]; then
    printf "Error: CLI script is not executable: %s\n" "$script" >&2
    exit 1
  fi
  if [[ ! -f "configs/fish/completions/$cmd.fish" ]]; then
    printf "Error: missing Fish completion for cli/%s.sh\n" "$cmd" >&2
    exit 1
  fi
done

for comp in configs/fish/completions/*.fish; do
  cmd="$(basename "$comp" .fish)"
  if [[ ! -f "cli/$cmd.sh" ]]; then
    printf "Error: orphan Fish completion without cli/%s.sh\n" "$cmd" >&2
    exit 1
  fi
done

# 5. npmrc baseline and CI workflow templates
if [[ ! -s configs/npm/npmrc ]]; then
  printf "Error: missing or empty configs/npm/npmrc\n" >&2
  exit 1
fi

CI_TEMPLATES=()
while IFS= read -r f; do
  [[ -n "$f" ]] && CI_TEMPLATES+=("$f")
done < <(fd -g '*ci-workflow*.yml' plugins | sort)

if [[ ${#CI_TEMPLATES[@]} -gt 0 ]]; then
  actionlint "${CI_TEMPLATES[@]}"
fi

# 6. Optional local deployment sync drift check
if [[ "$CHECK_SYNC" == true ]]; then
  for manifest in plugins/*/plugin.json; do
    src_dir="$(dirname "$manifest")"
    plugin_name="$(basename "$src_dir")"
    dest_dir="$HOME/.gemini/config/plugins/$plugin_name"
    if [[ ! -d "$dest_dir" ]] || ! diff -qr -x '.DS_Store' "$src_dir" "$dest_dir" >/dev/null 2>&1; then
      printf "Error: plugin out of sync: %s -> %s\n" "$src_dir" "$dest_dir" >&2
      exit 1
    fi
  done

  shopt -s nullglob
  for deployed_manifest in "$HOME/.gemini/config/plugins"/*/plugin.json; do
    dest_dir="$(dirname "$deployed_manifest")"
    plugin_name="$(basename "$dest_dir")"
    [[ -f "plugins/$plugin_name/plugin.json" ]] && continue
    if [[ "$(jq -r '.repository // ""' "$deployed_manifest" 2>/dev/null || true)" == "https://github.com/Florencea/my-macos-build" ]]; then
      printf "Error: stale managed plugin deployed: %s\n" "$dest_dir" >&2
      exit 1
    fi
  done
  shopt -u nullglob

  for hook in configs/git/hooks/*.sh; do
    base="$(basename "$hook" .sh)"
    cmp -s "$hook" "$HOME/.config/git/hooks/$base" || {
      printf "Error: git hook out of sync: %s\n" "$base" >&2
      exit 1
    }
  done

  cmp -s configs/bash/bash_profile "$HOME/.bash_profile" || {
    printf "Error: ~/.bash_profile out of sync\n" >&2; exit 1
  }
  cmp -s configs/bash/bashrc "$HOME/.bashrc" || {
    printf "Error: ~/.bashrc out of sync\n" >&2; exit 1
  }
  cmp -s configs/zsh/zshenv "$HOME/.zshenv" || {
    printf "Error: ~/.zshenv out of sync\n" >&2; exit 1
  }
  cmp -s configs/zsh/zprofile "$HOME/.zprofile" || {
    printf "Error: ~/.zprofile out of sync\n" >&2; exit 1
  }
  cmp -s configs/zsh/zshrc "$HOME/.zshrc" || {
    printf "Error: ~/.zshrc out of sync\n" >&2; exit 1
  }
  cmp -s configs/fish/config.fish "$HOME/.config/fish/config.fish" || {
    printf "Error: config.fish out of sync\n" >&2; exit 1
  }

  for f in configs/fish/conf.d/*.fish configs/fish/functions/*.fish configs/fish/completions/*.fish; do
    rel="${f#configs/fish/}"
    cmp -s "$f" "$HOME/.config/fish/$rel" || {
      printf "Error: ~/.config/fish/%s out of sync\n" "$rel" >&2
      exit 1
    }
  done

  for script in cli/*.sh; do
    cmd="$(basename "$script" .sh)"
    expected="$REPO_DIR/$script"
    actual="$(readlink "$HOME/.local/bin/$cmd" 2>/dev/null || true)"
    if [[ "$actual" != "$expected" ]]; then
      printf "Error: symlink out of sync: ~/.local/bin/%s -> %s (expected %s)\n" "$cmd" "$actual" "$expected" >&2
      exit 1
    fi
  done
fi

printf "verify: ok\n"
