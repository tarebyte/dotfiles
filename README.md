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
- Language runtimes and editor tools from mise
- Apps and command-line tools from Homebrew, installed by mise
- macOS preferences: Caps Lock as Control, a bottom-right hot corner that
  locks the screen, and screenshots saved to `~/Pictures/Screenshots`
- Bash and Zsh configuration for [GitHub Codespaces](https://docs.github.com/en/codespaces/customizing-your-codespace/personalizing-codespaces-for-your-account#dotfiles)

## Installation

### Requirements

- macOS on Apple Silicon, or a GitHub Codespace on Ubuntu 24.04 or later
- Git, from the Xcode Command Line Tools on macOS

### macOS

This setup is personal. It makes fish the login shell, changes macOS preferences, and installs every app in `[bootstrap.packages]`. If you are not me, fork the repository and read `home/.config/mise/conf.d/bootstrap.toml` first.

```sh
git clone https://github.com/tarebyte/dotfiles ~/src/tarebyte/dotfiles && cd ~/src/tarebyte/dotfiles && ./script/setup
```

The first run installs Homebrew and mise, then asks for this Mac's environment, the name, email, and SSH signing public key that Git uses, and your GitHub username.

- The environment, `personal` or `work`, selects the per-Mac packages and Claude Code skills. Change it with `mise bootstrap -E work --save-env`.
- You can clone the repository anywhere. To move it later, run `./script/setup` again from the new path.

### Codespaces

Select this repository as your [dotfiles repository](https://docs.github.com/en/codespaces/customizing-your-codespace/personalizing-codespaces-for-your-account#dotfiles). Codespaces run `script/setup`, which links a few configs, installs command-line tools with mise, and installs Neovim and tmux plugins. The Codespace provides the Git identity.

## Usage

| Command | Purpose |
|---|---|
| `mise bootstrap` | Install or repair everything: packages, dotfiles, macOS preferences, and tools. |
| `mise dot apply` | Apply only the dotfiles and generated files: the Git config, `allowed_signers`, and the shared Claude Code settings. |
| `mise bootstrap status` | Show what differs from the config. |
| `mise bootstrap packages apply` | Install the missing packages. |
| `mise bootstrap packages prune --manager brew --dry-run` | List installed Homebrew packages that the config does not declare. |
| `brewup` | Abbreviation for `brew upgrade`, which upgrades every Homebrew package. |
| `mise run test` | Run shell checks and functional tests. |
| `mise run lint` | Check fish syntax and Lua formatting. |

Run `mise trust` in the repository once on each Mac before you use `mise run`.

### Customizing

| To change | Edit | Then run |
|---|---|---|
| Git config | `home/.config/git/config` | `mise dot apply` |
| Git name, email, signing key, or GitHub user | `mise vars git_name=...`, `mise vars git_email=...`, `mise vars git_signingkey=...`, or `mise vars github_user=...` | `mise dot apply` |
| A dotfile | the file under `home/`; `git add` a new one, because mise links only tracked files | `mise dot apply` |
| Homebrew packages | `[bootstrap.packages]` in `home/.config/mise/conf.d/bootstrap.toml`; per-Mac packages take `env = "personal"` | `mise bootstrap packages apply` |
| Machine setup: links, preferences, and hooks | `home/.config/mise/conf.d/bootstrap.toml` | `mise bootstrap` |
| Codespaces tools | `codespaces/mise.toml` | `script/install-codespace-tools` |
| Codespaces links | `script/setup-codespace` | `script/setup-codespace` |

Per-Mac files stay out of the repository:

- `~/.config/fish/local_env.fish` holds Fish environment variables. Copy `home/.config/fish/local_env.fish.example` to start.
- `~/.config/1Password/ssh/agent.toml` selects SSH keys outside 1Password's default vaults. Copy `templates/1password-ssh-agent.toml.example` to start.

Implementation details and contributor guidance are in [AGENTS.md](AGENTS.md).

## Authors and acknowledgment

Thanks to...

* [Zach Holman](https://github.com/holman/dotfiles)
* [Jason Long](https://github.com/jasonlong/dotfiles)
* [Wynn Netherland](https://github.com/pengwynn/dotfiles)
* [Brooks Swinnerton](https://github.com/bswinnerton/dotfiles)

## License

[ISC](LICENSE)
