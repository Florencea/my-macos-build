#!/usr/bin/env bash
# macOS bootstrap installer and local dotfiles/plugins/CLI sync
# Usage: ./scripts/install.sh [--sync]
set -euo pipefail

readonly BHPD_ROOT_CA_B64="LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUNCRENDQWF1Z0F3SUJBZ0lCQURBS0JnZ3Foa2pPUFFRREFqQThNUXN3Q1FZRFZRUUdFd0pVVnpFTk1Bc0cKQTFVRUNnd0VRa2hRUkRFZU1Cd0dBMVVFQXd3VlFraFFSQ0JKYm5SbGNtNWhiQ0JTYjI5MElFTkJNQjRYRFRJMgpNRGt4T1RFMU1qRXdPVm9YRFRNMk1Ea3hOakUxTWpFd09Wb3dQREVMTUFrR0ExVUVCaE1DVkZjeERUQUxCZ05WCkJBb01CRUpJVUVReEhqQWNCZ05WQkFNTUZVSklVRVFnU1c1MFpYSnVZV3dnVW05dmRDQkRRVEJaTUJNR0J5cUcKU000OUFnRUdDQ3FHU000OUF3RUhBMElBQk95elJsUngvMGR6SjBScDlkYTFiQmdCSmxMbFpqU0NmcFN6ZjBMcQpaeWRjeFo0c1NmWENuTyt4MUhZU1JEa3Y0RGlnYVZwckhaUE1OYldjQ1FsRnBsK2pnWjB3Z1pvd053WUpZSVpJCkFZYjRRZ0VOQkNvV0tFOVFUbk5sYm5ObElFZGxibVZ5WVhSbFpDQkRaWEowYVdacFkyRjBaU0JCZFhSb2IzSnAKZEhrd0hRWURWUjBPQkJZRUZBZitMVWdDeTNKKzEwMEcwdUJHQ1JVWVMvQnRNQjhHQTFVZEl3UVlNQmFBRkFmKwpMVWdDeTNKKzEwMEcwdUJHQ1JVWVMvQnRNQThHQTFVZEV3RUIvd1FGTUFNQkFmOHdEZ1lEVlIwUEFRSC9CQVFECkFnR0dNQW9HQ0NxR1NNNDlCQU1DQTBjQU1FUUNJRmxqSXZKenIyWHJ5Y0FvYzgybVpjU2J3QzRPa1h3NExkQ3IKcU13SlpDWkRBaUJub2xGWjdLRUhtZWlUOU5xYUpmSEtSeW5rMzAwUDhSaDd1eDl2cWZIemNRPT0KLS0tLS1FTkQgQ0VSVElGSUNBVEUtLS0tLQo="
readonly BHGS_ROOT_CA_B64="LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUNCVENDQWF1Z0F3SUJBZ0lCQURBS0JnZ3Foa2pPUFFRREFqQThNUXN3Q1FZRFZRUUdFd0pVVnpFTk1Bc0cKQTFVRUNnd0VRa2hIVXpFZU1Cd0dBMVVFQXd3VlFraEhVeUJKYm5SbGNtNWhiQ0JTYjI5MElFTkJNQjRYRFRJMgpNRGt4T1RFMU5UUTBNbG9YRFRNMk1Ea3hOakUxTlRRME1sb3dQREVMTUFrR0ExVUVCaE1DVkZjeERUQUxCZ05WCkJBb01CRUpJUjFNeEhqQWNCZ05WQkFNTUZVSklSMU1nU1c1MFpYSnVZV3dnVW05dmRDQkRRVEJaTUJNR0J5cUcKU000OUFnRUdDQ3FHU000OUF3RUhBMElBQkZGOVk0d0N5TVNnbzNJSjU2QnZOaE12Mnh2a2Y4MC9id2dCOGhILwpFZHhzUktYTS91YjhBWTlldmxaR0VzQlpUZzJaS0ZIT0dMajBpNngyWldUanA3T2pnWjB3Z1pvd053WUpZSVpJCkFZYjRRZ0VOQkNvV0tFOVFUbk5sYm5ObElFZGxibVZ5WVhSbFpDQkRaWEowYVdacFkyRjBaU0JCZFhSb2IzSnAKZEhrd0hRWURWUjBPQkJZRUZHMGU4VXdmZERWTlJ1N3RodXh1TmhmRVk0RG1NQjhHQTFVZEl3UVlNQmFBRkcwZQo4VXdmZERWTlJ1N3RodXh1TmhmRVk0RG1NQThHQTFVZEV3RUIvd1FGTUFNQkFmOHdEZ1lEVlIwUEFRSC9CQVFECkFnR0dNQW9HQ0NxR1NNNDlCQU1DQTBnQU1FVUNJUUNmd0JISXNaTVdHWUZEbVNFNHVuQlNlUUZidkZLMzU0NHUKQ1hadVYwRlhTd0lnR0hwRDVWMGN4RmluS2VtenJVMU1ZQklpZXB0SnVEVmFQSnVhK2Qya3JHST0KLS0tLS1FTkQgQ0VSVElGSUNBVEUtLS0tLQo="

init_sudo_touchid() {
  # Initialize sudo timestamp database to avoid fresh-install prompt races
  sudo -v

  if ! grep -Eq '^[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so' /etc/pam.d/sudo_local 2>/dev/null; then
    if [[ -f /etc/pam.d/sudo_local.template ]]; then
      sudo sh -c 'awk "{sub(/^#auth/, \"auth\"); print}" /etc/pam.d/sudo_local.template > /etc/pam.d/sudo_local'
    else
      sudo sh -c 'printf "# sudo_local: local authentication customization for sudo\nauth       sufficient     pam_tid.so\n" > /etc/pam.d/sudo_local'
    fi
    sudo chmod 444 /etc/pam.d/sudo_local
  fi
}

trust_internal_ca() {
  local ca_name="$1"
  local ca_b64="$2"
  local trust_dump

  trust_dump="$(security dump-trust-settings -d 2>/dev/null || true)"
  if [[ -n "$trust_dump" ]] && awk -v cn="$ca_name" '
    $0 ~ ("Cert [0-9]+:.*" cn) { in_cert=1; next }
    /^Cert [0-9]+:/ { in_cert=0 }
    in_cert && /Trust Setting/ { trusted=1 }
    END { exit !trusted }
  ' <<<"$trust_dump"; then
    return 0
  fi

  local cert_tmp
  cert_tmp="$(mktemp -t ca_cert.XXXXXX)"

  base64 -d <<<"$ca_b64" >"$cert_tmp"
  sudo security add-trusted-cert \
    -d \
    -r trustRoot \
    -p ssl \
    -k /Library/Keychains/System.keychain \
    "$cert_tmp" >/dev/null 2>&1 || true

  rm -f "$cert_tmp"
}

install_internal_cas() {
  trust_internal_ca "BHPD Internal Root CA" "$BHPD_ROOT_CA_B64"
  trust_internal_ca "BHGS Internal Root CA" "$BHGS_ROOT_CA_B64"
}

setup_homebrew() {
  if [[ -x "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x "/usr/local/bin/brew" ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi

  if ! command -v brew >/dev/null 2>&1; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [[ -x "/opt/homebrew/bin/brew" ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x "/usr/local/bin/brew" ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi

  export HOMEBREW_NO_AUTO_UPDATE=1
  export HOMEBREW_NO_ENV_HINTS=1
  export HOMEBREW_NO_ASK=1
  export HOMEBREW_AUTO_UPDATE_QUIET=1
  export HOMEBREW_CURL_RETRIES=3
}

configure_key_remapping() {
  # Disable CursorUIViewService floating indicator & Caps Lock delay
  defaults write kCFPreferencesAnyApplication TSMLanguageIndicatorEnabled -int 0
  defaults write com.apple.HIToolbox AppleCapsLockPressAndHoldToggleOff -int 1
  hidutil property --set '{"CapsLockDelayOverride":0}' >/dev/null 2>&1 || true

  mkdir -p "$HOME/Library/LaunchAgents"
  local key_remap_plist="$HOME/Library/LaunchAgents/com.local.KeyRemapping.plist"
  local key_remap_content='<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.local.KeyRemapping</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/hidutil</string>
    <string>property</string>
    <string>--set</string>
    <string>{"CapsLockDelayOverride":0}</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>'

  if [[ ! -f "$key_remap_plist" ]] || ! printf '%s\n' "$key_remap_content" | cmp -s - "$key_remap_plist"; then
    printf '%s\n' "$key_remap_content" >"$key_remap_plist"
    chmod 644 "$key_remap_plist"
    launchctl bootout "gui/$(id -u)/com.local.KeyRemapping" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "$key_remap_plist" 2>/dev/null || true
  elif ! launchctl print "gui/$(id -u)/com.local.KeyRemapping" >/dev/null 2>&1; then
    launchctl bootstrap "gui/$(id -u)" "$key_remap_plist" 2>/dev/null || true
  fi

  if [[ "$(defaults read /Library/Preferences/FeatureFlags/Domain/UIKit.plist redesigned_text_cursor 2>/dev/null || true)" != *"Enabled = 0"* ]]; then
    sudo mkdir -p /Library/Preferences/FeatureFlags/Domain
    sudo defaults write /Library/Preferences/FeatureFlags/Domain/UIKit.plist redesigned_text_cursor -dict Enabled -bool false
  fi
}

configure_macos_defaults() {
  defaults write -g ApplePressAndHoldEnabled -bool false
  defaults write -g InitialKeyRepeat -int 12
  defaults write -g KeyRepeat -int 1
  defaults write -g NSAutomaticCapitalizationEnabled -bool false
  defaults write -g NSAutomaticDashSubstitutionEnabled -bool false
  defaults write -g NSAutomaticInlinePredictionEnabled -bool false
  defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false
  defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
  defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
  defaults write -g NSAutomaticTextCompletionEnabled -bool false
  defaults write -g UIKitRedesignedTextCursorEnabled -bool false
  defaults write -g WebAutomaticSpellingCorrectionEnabled -bool false
  defaults write -g NSWindowResizeTime -float 0.001
  defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false

  configure_key_remapping

  # Terminal configuration: prevent disk I/O freezes
  defaults write com.apple.Terminal ApplePersistenceIgnoreState -bool true
  defaults write com.apple.Terminal NSQuitAlwaysKeepsWindows -bool false

  # Prevent .DS_Store generation on Network & USB volumes
  defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
  defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

  # Suppress crash reporter UI dialogs
  defaults write com.apple.CrashReporter DialogType none

  # Accelerate DMG mounting by skipping validation
  defaults write com.apple.frameworks.diskimages skip-verify -bool true
  defaults write com.apple.frameworks.diskimages skip-verify-locked -bool true
  defaults write com.apple.frameworks.diskimages skip-verify-remote -bool true
}

disable_spotlight_and_siri() {
  if ! grep -q "Indexing disabled" < <(mdutil -s / 2>/dev/null || true); then
    sudo mdutil -a -i off >/dev/null 2>&1 || true
    sudo mdutil -a -E >/dev/null 2>&1 || true
  fi
  sudo defaults write /Library/Preferences/com.apple.SpotlightServer.plist ExternalVolumesIndexed -bool false

  [[ -f "$HOME/.metadata_never_index" ]] || touch "$HOME/.metadata_never_index" 2>/dev/null || true

  /usr/libexec/PlistBuddy -c "Set :AppleSymbolicHotKeys:64:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Set :AppleSymbolicHotKeys:65:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist 2>/dev/null || true
  defaults -currentHost write com.apple.Spotlight MenuItemHidden -int 1 2>/dev/null || true

  defaults write com.apple.assistant.support "Assistant Enabled" -bool false
  defaults write com.apple.speech.recognition.AppleSpeechRecognition.prefs DictationIMMasterDictationSwitch -bool false
  defaults write com.apple.suggestions "SuggestionsAppLibraryEnabled" -bool false
  defaults write com.apple.suggestions "SuggestionsCalendarEnabled" -bool false
  defaults write com.apple.suggestions "SuggestionsEmailEnabled" -bool false
  defaults write com.apple.assistant.backedup "Logging Enabled" -bool false
  sudo defaults write /Library/Preferences/com.apple.SubmitDiagInfo AutoSubmit -bool false

  if ! grep -q 'com.apple.Terminal' < <(defaults read com.apple.suggestions SiriCanLearnFromAppBlacklist 2>/dev/null || true); then
    defaults write com.apple.suggestions SiriCanLearnFromAppBlacklist -array-add "com.apple.Terminal"
  fi
  if ! grep -q 'com.apple.Terminal' < <(defaults read com.apple.suggestions AppCanShowSiriSuggestionsBlacklist 2>/dev/null || true); then
    defaults write com.apple.suggestions AppCanShowSiriSuggestionsBlacklist -array-add "com.apple.Terminal"
  fi
}

configure_git_and_hostname() {
  git config --global user.name "Florencea"
  git config --global user.email "bearflorencea@gmail.com"
  git config --global core.editor "nano"
  git config --global init.defaultBranch main
  git config --global push.autoSetupRemote true
  git config --global pull.rebase false
  git config --global core.quotepath false

  local target_hostname="florenceambp"
  if [[ "$(scutil --get HostName 2>/dev/null || true)" != "$target_hostname" ]]; then
    sudo scutil --set HostName "$target_hostname"
  fi
}

resolve_repo_dir() {
  local script_path repo_dir
  script_path="$(realpath "$0")"
  repo_dir="$(cd "$(dirname "$script_path")/.." && pwd)"
  if [[ ! -d "$repo_dir/configs" || ! -d "$repo_dir/plugins" || ! -d "$repo_dir/cli" ]]; then
    printf "Error: local my-macos-build repository not found at %s\n" "$repo_dir" >&2
    exit 1
  fi
  printf '%s' "$repo_dir"
}

copy_file() {
  local src_path="$1"
  local dest_path="$2"

  mkdir -p "$(dirname "$dest_path")"
  if [[ -L "$dest_path" ]]; then
    rm -f "$dest_path"
  fi
  if [[ ! -f "$dest_path" ]] || ! cmp -s "$src_path" "$dest_path"; then
    cp -f "$src_path" "$dest_path"
  fi
}

deploy_dotfiles() {
  local repo_dir="$1"
  local f base

  mkdir -p "$HOME/.config/git/hooks"
  shopt -s nullglob
  for f in "$repo_dir"/configs/git/hooks/*.sh; do
    base="$(basename "$f" .sh)"
    copy_file "$f" "$HOME/.config/git/hooks/$base"
    chmod +x "$HOME/.config/git/hooks/$base"
  done
  git config --global core.hooksPath "$HOME/.config/git/hooks"

  copy_file "$repo_dir/configs/bash/bash_profile" "$HOME/.bash_profile"
  copy_file "$repo_dir/configs/bash/bashrc" "$HOME/.bashrc"

  [[ -f "$HOME/.hushlogin" ]] || touch "$HOME/.hushlogin"
  copy_file "$repo_dir/configs/zsh/zshenv" "$HOME/.zshenv"
  copy_file "$repo_dir/configs/zsh/zprofile" "$HOME/.zprofile"
  copy_file "$repo_dir/configs/zsh/zshrc" "$HOME/.zshrc"

  copy_file "$repo_dir/configs/fish/config.fish" "$HOME/.config/fish/config.fish"
  for f in "$repo_dir"/configs/fish/conf.d/*.fish; do
    copy_file "$f" "$HOME/.config/fish/conf.d/$(basename "$f")"
  done
  for f in "$repo_dir"/configs/fish/functions/*.fish; do
    copy_file "$f" "$HOME/.config/fish/functions/$(basename "$f")"
  done
  for f in "$repo_dir"/configs/fish/completions/*.fish; do
    copy_file "$f" "$HOME/.config/fish/completions/$(basename "$f")"
  done
  shopt -u nullglob
}

deploy_antigravity_plugins() {
  local repo_dir="$1"
  local manifest src_dir plugin_name dest_dir staging_dir deployed_manifest
  local repo_url="https://github.com/Florencea/my-macos-build"

  mkdir -p "$HOME/.gemini/config/plugins"
  shopt -s nullglob
  for manifest in "$repo_dir"/plugins/*/plugin.json; do
    src_dir="$(dirname "$manifest")"
    plugin_name="$(basename "$src_dir")"
    dest_dir="$HOME/.gemini/config/plugins/$plugin_name"

    if [[ -d "$dest_dir" ]] && diff -qr -x '.DS_Store' "$src_dir" "$dest_dir" >/dev/null 2>&1; then
      continue
    fi

    staging_dir="${dest_dir}.tmp.$$"
    rm -rf "${staging_dir:?}"
    mkdir -p "$staging_dir"
    cp -R -c "$src_dir/." "$staging_dir/" 2>/dev/null || cp -R "$src_dir/." "$staging_dir/"
    find "$staging_dir" -name '.DS_Store' -delete 2>/dev/null || true
    rm -rf "${dest_dir:?}"
    mv "$staging_dir" "$dest_dir"
  done

  # Prune stale plugins previously deployed by this repository
  for deployed_manifest in "$HOME/.gemini/config/plugins"/*/plugin.json; do
    dest_dir="$(dirname "$deployed_manifest")"
    plugin_name="$(basename "$dest_dir")"
    [[ -f "$repo_dir/plugins/$plugin_name/plugin.json" ]] && continue
    if command -v jq >/dev/null 2>&1; then
      if [[ "$(jq -r '.repository // ""' "$deployed_manifest" 2>/dev/null || true)" == "$repo_url" ]]; then
        rm -rf "${dest_dir:?}"
      fi
    elif grep -Fq "\"repository\": \"$repo_url\"" "$deployed_manifest" 2>/dev/null; then
      rm -rf "${dest_dir:?}"
    fi
  done
  shopt -u nullglob
}

link_cli_scripts() {
  local repo_dir="$1"
  local cli_dir="$repo_dir/cli"

  mkdir -p "$HOME/.local/bin"

  local -a scripts=()
  local script base cmd_name link_path
  shopt -s nullglob
  scripts=("$cli_dir"/*.sh)
  shopt -u nullglob

  if [[ ${#scripts[@]} -gt 0 ]]; then
    for script in "${scripts[@]}"; do
      [[ -f "$script" ]] || continue
      [[ -x "$script" ]] || chmod +x "$script"
      base="$(basename "$script")"
      cmd_name="${base%.sh}"
      link_path="$HOME/.local/bin/$cmd_name"
      if [[ "$(readlink "$link_path" 2>/dev/null || true)" != "$script" ]]; then
        ln -sfn "$script" "$link_path"
      fi
    done
  fi

  # Prune broken symlinks whose target pointed into $cli_dir
  local -a bin_entries=()
  local link target
  shopt -s nullglob
  bin_entries=("$HOME/.local/bin"/*)
  shopt -u nullglob

  if [[ ${#bin_entries[@]} -gt 0 ]]; then
    for link in "${bin_entries[@]}"; do
      if [[ -L "$link" && ! -e "$link" ]]; then
        target="$(readlink "$link" 2>/dev/null || true)"
        if [[ "$target" == "$cli_dir"* ]]; then
          rm -f "$link"
        fi
      fi
    done
  fi
}

refresh_font_cache() {
  if ! command -v atsutil >/dev/null 2>&1; then
    return 0
  fi

  atsutil databases -removeUser >/dev/null 2>&1 || true
  killall -9 fontd 2>/dev/null || true
  # Trigger Mach-demand respawn of com.apple.fonts so fontregistry.user rebuilds immediately
  atsutil fonts -list >/dev/null 2>&1 || true
}

install_casks() {
  local installed
  installed="$(brew list --cask -1 2>/dev/null || true)"
  local -a to_install=()
  local -a font_casks=()
  local cask
  for cask in "$@"; do
    if ! grep -Fxq "$cask" <<<"$installed"; then
      to_install+=("$cask")
      if [[ "$cask" == font-* ]]; then
        font_casks+=("$cask")
      fi
    fi
  done
  if [[ ${#to_install[@]} -gt 0 ]]; then
    brew install --cask "${to_install[@]}" || true
    if [[ ${#font_casks[@]} -gt 0 ]]; then
      local after_installed
      after_installed="$(brew list --cask -1 2>/dev/null || true)"
      for cask in "${font_casks[@]}"; do
        if grep -Fxq "$cask" <<<"$after_installed"; then
          refresh_font_cache
          break
        fi
      done
    fi
  fi
}

install_formulas() {
  local brew_opt="${HOMEBREW_PREFIX:-/opt/homebrew}/opt"
  local installed
  installed="$(brew list --formula -1 2>/dev/null || true)"
  local -a to_install=()
  local formula
  for formula in "$@"; do
    if ! grep -Fxq "$formula" <<<"$installed" && [[ ! -d "$brew_opt/$formula" ]]; then
      to_install+=("$formula")
    fi
  done
  if [[ ${#to_install[@]} -gt 0 ]]; then
    brew install --formula "${to_install[@]}" || true
  fi
}

install_packages() {
  install_casks \
    1password-cli \
    font-inter \
    font-jetbrains-mono \
    istat-menus@6 \
    logi-options+ \
    1password \
    microsoft-edge \
    keka \
    iina \
    visual-studio-code \
    cloudflare-warp

  install_formulas \
    actionlint \
    ast-grep \
    fd \
    ffmpeg \
    fish \
    fnm \
    gifski \
    jq \
    mtr \
    ripgrep \
    shellcheck \
    shfmt \
    yq \
    yt-dlp
}

configure_fish_shell() {
  local fish_bin="${HOMEBREW_PREFIX:-/opt/homebrew}/bin/fish"
  if [[ ! -x "$fish_bin" ]]; then
    return 0
  fi

  if ! grep -Fxq "$fish_bin" /etc/shells; then
    printf '%s\n' "$fish_bin" | sudo tee -a /etc/shells >/dev/null
  fi

  local user_shell
  user_shell="$(dscl . -read "/Users/$USER" UserShell 2>/dev/null | awk '{print $2}' || true)"
  if [[ "$user_shell" != "$fish_bin" ]]; then
    sudo dscl . -create "/Users/$USER" UserShell "$fish_bin"
  fi
}

configure_apps() {
  # iStat Menus 6 License
  defaults write com.bjango.istatmenus license6 -dict email "982092332@qq.com" serial "GAWAE-FCWQ3-P8NYB-C7GF7-NEDRT-Q5DTB-MFZG6-6NEQC-CRMUD-8MZ2K-66SRB-SU8EW-EDLZ9-TGH3S-8SGA"
}

setup_node_fnm() {
  local repo_dir="$1"
  local npmrc_template="$repo_dir/configs/npm/npmrc"

  if ! command -v fnm >/dev/null 2>&1; then
    return 0
  fi

  eval "$(fnm env --shell bash)"
  local fnm_installed
  fnm_installed="$(fnm list 2>/dev/null || true)"
  if ! grep -Eq 'v[0-9]+\.[0-9]+\.[0-9]+.*default' <<<"$fnm_installed"; then
    fnm install --lts
    fnm default lts-latest
  fi

  local -a npm_args=()
  local key val
  while IFS='=' read -r key val; do
    [[ -z "$key" || "$key" == \#* ]] && continue
    npm_args+=("$key" "$val")
  done <"$npmrc_template"

  if [[ ${#npm_args[@]} -gt 0 ]]; then
    fnm exec --using=default npm config set "${npm_args[@]}"
  fi
}

restart_input_services() {
  killall cfprefsd 2>/dev/null || true
  killall CursorUIViewService 2>/dev/null || true
  pkill -HUP -f "/System/Library/Input Methods/TCIM.app" 2>/dev/null || true
}

main() {
  local sync_only=false
  case "${1:-}" in
    "") ;;
    --sync)
      sync_only=true
      ;;
    *)
      printf "Usage: %s [--sync]\n" "$0" >&2
      exit 2
      ;;
  esac

  local repo_dir
  repo_dir="$(resolve_repo_dir)"

  if [[ "$sync_only" == true ]]; then
    deploy_dotfiles "$repo_dir"
    deploy_antigravity_plugins "$repo_dir"
    link_cli_scripts "$repo_dir"
    return 0
  fi

  init_sudo_touchid
  install_internal_cas
  setup_homebrew
  configure_macos_defaults
  disable_spotlight_and_siri
  configure_git_and_hostname
  deploy_dotfiles "$repo_dir"
  deploy_antigravity_plugins "$repo_dir"
  link_cli_scripts "$repo_dir"
  install_packages
  configure_fish_shell
  configure_apps
  setup_node_fnm "$repo_dir"
  restart_input_services
}

main "$@"
