# https://github.com/Homebrew/install/blob/abe5c4fe830cf6c36d1916b9eaac3ee818c949b8/uninstall.sh#L68-L73
switch (uname -m)
    case arm64
        set -gx HOMEBREW_PREFIX /opt/homebrew
    case "*"
        set -gx HOMEBREW_PREFIX /usr/local
end

fish_config theme choose catppuccin-mocha

############
# Homebrew #
############

if test -d $HOMEBREW_PREFIX
    set -gx HOMEBREW_CELLAR "$HOMEBREW_PREFIX/Cellar"
    set -gx HOMEBREW_REPOSITORY $HOMEBREW_PREFIX

    set -q PATH; or set PATH ''
    fish_add_path -gp "$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin"
    set -q MANPATH; or set MANPATH ''
    set -gx MANPATH "$HOMEBREW_PREFIX/share/man" $MANPATH
    set -q INFOPATH; or set INFOPATH ''
    set -gx INFOPATH "$HOMEBREW_PREFIX/share/info" $INFOPATH
end

#######
# ENV #
#######

set -gx BAT_THEME ansi
set -gx EDITOR nvim
# `brew bundle --global` reads the Brewfile mise links here. Not XDG_CONFIG_HOME,
# which would move lazygit's config out of ~/Library/Application Support.
set -gx HOMEBREW_BUNDLE_FILE_GLOBAL $HOME/.config/homebrew/Brewfile

set -gx FZF_DEFAULT_OPTS_FILE $HOME/.config/fzf/config
set -gx FZF_DEFAULT_COMMAND "rg --files --hidden --follow --no-messages --glob '!.git/*'"
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
set -gx FZF_TMUX 1

# fzf.fish, cloned by mise ([bootstrap.repos] in mise/conf.d/bootstrap.toml).
set -l fzf_fish $HOME/.local/share/fzf.fish
if test -d $fzf_fish
    set -a fish_function_path $fzf_fish/functions
    set -a fish_complete_path $fzf_fish/completions
    source $fzf_fish/conf.d/fzf.fish
end

set -gx ITERM_ENABLE_SHELL_INTEGRATION_WITH_TMUX YES
set -gx OBJC_DISABLE_INITIALIZE_FORK_SAFETY YES

if test (uname -s) = Darwin
    set -gx SSH_AUTH_SOCK "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
end

set -gx PROJECTS $HOME/src

# DOTFILES resolves from this file's own real path — config.fish is
# linked from <repo>/home/.config/fish/config.fish, so four dirname
# levels above the resolved path is the repo root, wherever it lives.
set -l _config_real (realpath (status filename))
set -gx DOTFILES (dirname (dirname (dirname (dirname $_config_real))))
set -e _config_real

test -f "$HOME/.config/fish/local_env.fish"; and source $HOME/.config/fish/local_env.fish

####################
# Additional Paths #
####################

if test -d $HOME/.bin
    fish_add_path -aP $HOME/.bin
end

if test -d $HOME/.docker/bin
    fish_add_path -aP $HOME/.docker/bin
end

if test -d $HOME/.local/bin
    fish_add_path -aP $HOME/.local/bin
end

#####################
# Other adjustments #
#####################

set -U fish_greeting

###########################
# Aliases & Abbreviations #
###########################

abbr -ag gp git push
abbr -ag tn tmux new-session -A -s
abbr -ag lg lazygit
abbr -ag ":e" $EDITOR
abbr -ag "+x" "chmod u+x"
abbr -ag j z

alias ls "ls -GpF"
alias vi $EDITOR
alias vim $EDITOR
alias whereami pwd

if test -f /Applications/Tailscale.app/Contents/MacOS/Tailscale
    alias tailscale /Applications/Tailscale.app/Contents/MacOS/Tailscale
end

test -x "$HOME/.local/bin/mise"; and "$HOME/.local/bin/mise" activate fish | source

type -q zoxide; and zoxide init fish | source
type -q starship; and starship init fish | source
