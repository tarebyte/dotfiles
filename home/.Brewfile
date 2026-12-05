# Homebrew packages for every Mac. A pre-user hook in mise's bootstrap.toml
# runs `brew bundle --no-upgrade`, which installs the missing ones; the `brewup`
# abbreviation installs and upgrades them. Preview
# removals with `brew bundle cleanup --global`; add `--force` to remove.

# This Mac's environment ("personal" or "work"), from ~/.config/dotfiles/env,
# which mise renders from the dotfiles_env var.
dotfiles_env = File.read(File.expand_path("~/.config/dotfiles/env")).strip rescue ""

brew "bat"
brew "diff-so-fancy"
brew "fd"
brew "fish"
brew "fswatch"
brew "fzf"
brew "git"
brew "git-lfs"
brew "gh"
brew "htop"
brew "imagemagick"
brew "jq"
brew "lazygit"
brew "neovim"
brew "pandoc"
brew "ripgrep"
brew "shellcheck"
brew "starship"
brew "tmux"
brew "tuicr"
brew "unar"
brew "uv"
brew "vale"
brew "watchman"
brew "wifi-password"
brew "zoxide"

cask "1password-cli"
cask "dash"
cask "gpg-suite"
cask "iterm2"
cask "orbstack"
cask "raycast"
cask "spotify"

# Per-Mac packages. Add an `if dotfiles_env == "work"` block the same way.
if dotfiles_env == "personal"
  brew "mariadb"
  brew "postgresql@18"
  cask "calibre"
  cask "protonvpn"
  cask "rider"
  cask "send-to-kindle"
  cask "tableplus"
end
