# ~/

[![CI](https://github.com/tarebyte/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/tarebyte/dotfiles/actions/workflows/ci.yml)

My macOS and GitHub Codespaces dotfiles. On macOS they are managed with [mise](https://mise.jdx.dev/).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/screenshot-dark.png">
  <source media="(prefers-color-scheme: light)" srcset=".github/screenshot-light.png">
  <img alt="tmux and Neovim editing Ruby" src=".github/screenshot-dark.png">
</picture>

## Features

- Fish, Starship, and tmux
- Neovim with LazyVim
- Git configuration and aliases
- Language runtimes and editor tooling through mise
- Homebrew applications and command-line tools, from a Brewfile
- macOS preferences, including Caps Lock mapped to Control and a bottom-right
  hot corner that locks the screen, with screenshots saved to `~/Pictures/Screenshots`
- Bash/Zsh configuration and bootstrap tooling for [GitHub Codespaces](https://docs.github.com/en/codespaces/customizing-your-codespace/personalizing-codespaces-for-your-account#dotfiles)

## Installation

### Requirements

- macOS on Apple Silicon, or a GitHub Codespace on Ubuntu 22.04 or later
- Git (on macOS, the Xcode Command Line Tools)

### macOS

This is a personal setup. It makes fish the login shell, maps Caps Lock to Control, sets a hot corner, and installs the apps in the Brewfile. If you are not me, fork the repository and read `home/.config/homebrew/Brewfile` and `home/.config/mise/conf.d/bootstrap.toml` before running it.

```sh
git clone https://github.com/tarebyte/dotfiles ~/src/tarebyte/dotfiles && cd ~/src/tarebyte/dotfiles && MISE_ENV=personal ./script/setup
```

Use `MISE_ENV=work` on a work Mac. The value selects the Mac-specific packages in the Brewfile and is saved to `~/.config/mise/miserc.local.toml`. The Brewfile has only a `personal` block so far; add a `work` block for work-only packages.

Keep that clone path; `dotfiles.root` in the mise config expects it. In a fork, clone wherever you like and change `root` under `[settings.dotfiles]` in `bootstrap.toml` to match. Also change the clone path that the `dotfiles` job in `.github/workflows/ci.yml` links. The first run installs Homebrew and mise, then prompts for the email and SSH signing public key used by Git.

### Codespaces

Select this repository as your [dotfiles repository](https://docs.github.com/en/codespaces/customizing-your-codespace/personalizing-codespaces-for-your-account#dotfiles). Codespaces run `script/setup`, which installs the command-line tools with mise, links a few configs, and syncs Neovim and tmux plugins. Codespaces use the identity provided by the environment.

## Usage

Re-run `mise bootstrap` at any time to apply changes or repair the installation.

| Command | Purpose |
|---|---|
| `mise bootstrap` | Install or refresh everything: packages, dotfiles, macOS preferences, and tools. |
| `mise dot apply` | Refresh only the dotfiles and the generated files: the Git config, `allowed_signers`, and the shared Claude Code settings. |
| `mise bootstrap status` | Show what differs from the config. |
| `brew bundle --global` | Install the packages in the Brewfile. |
| `brew bundle cleanup --global` | List installed packages that the Brewfile does not declare. |
| `brewup` | Upgrade Homebrew packages. |
| `mise run test` | Run shell checks and functional tests. |
| `mise run lint` | Check fish syntax and Lua formatting. |

The `mise run` tasks are defined in the repository's `mise.toml`. Run `mise trust` in the repository once on each Mac before using them.

### Customizing

- Edit `home/.config/git/config`, then run `mise dot apply`.
- Per-host Git email and SSH signing public key are mise vars; change one with
  `mise vars git_email=...`, then run `mise dot apply`.
- 1Password SSH key selection is also per-host. If a key is outside a default
  vault, copy `templates/1password-ssh-agent.toml.example` to
  `~/.config/1Password/ssh/agent.toml` and select that machine's item and vault.
- Put machine-local Fish environment variables in `~/.config/fish/local_env.fish`.
  Copy `home/.config/fish/local_env.fish.example` to start.
- Add macOS files under `home/`, `git add` them, then run `mise dot apply`.
  mise links only files Git tracks. Shared configs stay in `home/`; link them
  for Codespaces in `script/setup-codespace`. Codespaces-only files go in
  `codespaces/`.
- Add Homebrew packages to `home/.config/homebrew/Brewfile`. Packages for one
  kind of Mac go in an environment block, such as `personal`.
- Machine setup (links, preferences, hooks) lives in
  `home/.config/mise/conf.d/bootstrap.toml`.
- Codespaces command-line tools live in `codespaces/mise.toml`.

Implementation details and contributor guidance are in [AGENTS.md](AGENTS.md).

## Authors and acknowledgment

Thanks to...

* [Zach Holman](https://github.com/holman/dotfiles)
* [Jason Long](https://github.com/jasonlong/dotfiles)
* [Wynn Netherland](https://github.com/pengwynn/dotfiles)
* [Brooks Swinnerton](https://github.com/bswinnerton/dotfiles)

## License

[ISC](LICENSE)
