if status is-interactive
    if type -q fnm
        fnm env --use-on-cd --shell fish | source
    end
else if not set -q FNM_MULTISHELL_PATH; and test -d "$HOME/.local/share/fnm/aliases/default/bin"
    fish_add_path -g --prepend --move "$HOME/.local/share/fnm/aliases/default/bin"
end
