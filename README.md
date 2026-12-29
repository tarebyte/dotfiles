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
- Claude Code settings and output styles
- Skills, MCP servers, and personal instructions for Claude Code, Codex, Copilot,
  and OpenCode. [APM](https://microsoft.github.io/apm/) installs the skills and
  servers.
- Language runtimes and editor tools from mise
- Apps and command-line tools from Homebrew, installed by mise
- macOS preferences: Caps Lock as Control, a bottom-right hot corner that
  locks the screen, and screenshots saved to `~/Pictures/Screenshots`
- Bash and Zsh configuration for [GitHub Codespaces](https://docs.github.com/en/codespaces/customizing-your-codespace/personalizing-codespaces-for-your-account#dotfiles)

## Installation

### Requirements

- macOS on Apple Silicon, or a GitHub Codespace on Ubuntu 24.04 or later
- Git, from the Xcode Command Line Tools on macOS
- On macOS, 1Password with its SSH agent turned on and an SSH key in it. Git signs commits with that key, and setup asks for its public key. Add the key to GitHub as a signing key so GitHub shows your commits as verified.
- A [Nerd Font](https://www.nerdfonts.com/) in your terminal, for the icons in tmux and Neovim

### macOS

This setup is personal. It makes fish the login shell, changes macOS preferences, and installs the packages in `[bootstrap.packages]`. If you are not me, fork the repository and read `home/.config/mise/conf.d/bootstrap.toml` first.

```sh
git clone https://github.com/tarebyte/dotfiles ~/src/tarebyte/dotfiles && cd ~/src/tarebyte/dotfiles && ./script/setup
```

The first run installs Homebrew and mise. It then asks for this Mac's environment, your Git name, email, and SSH signing public key, and your GitHub username.

After the first run, open a new terminal and run `gh auth login`. Git and the GitHub MCP server use that sign-in.

- The environment, `personal` or `work`, selects the per-Mac packages and Claude Code settings. Change it with `mise bootstrap -E work --save-env`.
- You can clone the repository anywhere. To move it later, run `./script/setup` again from the new path.

### Codespaces

Select this repository as your [dotfiles repository](https://docs.github.com/en/codespaces/customizing-your-codespace/personalizing-codespaces-for-your-account#dotfiles). Codespaces run `script/setup`, which links a few configs, installs command-line tools with mise, and installs Neovim and tmux plugins. The Codespace provides the Git identity. Codespaces use bash or zsh, not fish. Put per-Codespace overrides in `~/.shellrc.local`. `script/install-codespace-tools` writes its log to `~/.local/state/dotfiles/bootstrap.log`.

## Usage

| Command | Purpose |
|---|---|
| `mise bootstrap` | Install or repair everything: packages, dotfiles, macOS preferences, and tools. |
| `mise dot apply` | Apply only the dotfiles: links, the Git config, `allowed_signers`, and the shared Claude Code settings. |
| `mise bootstrap status` | Show what differs from the config. |
| `mise bootstrap packages apply` | Install the missing packages. |
| `mise bootstrap packages prune --manager brew --dry-run` | List installed Homebrew packages that the config does not declare. |
| `brewup` | Abbreviation for `brew upgrade`, which upgrades every Homebrew package. |

### Customizing

| To change | Edit | Then run |
|---|---|---|
| Git config | `home/.config/git/config` | `mise dot apply` |
| Git name, email, signing key, or GitHub user | `mise vars <name>=<value>` for `git_name`, `git_email`, `git_signingkey`, or `github_user` | `mise dot apply` |
| A dotfile | the file under `home/`; `git add` a new one, because mise links only tracked files | `mise dot apply` |
| Language runtimes and editor tools | `home/.config/mise/config.toml` | `mise install` |
| Agent skills, MCP servers, and language servers | `home/.apm/apm.yml` | `mise run skills` |
| Homebrew packages | `[bootstrap.packages]` in `home/.config/mise/conf.d/bootstrap.toml`; per-Mac packages take `env = "personal"` | `mise bootstrap packages apply` |
| Machine setup: links, preferences, and hooks | `home/.config/mise/conf.d/bootstrap.toml` | `mise bootstrap` |
| Codespaces tools | `codespaces/mise.toml` | `script/install-codespace-tools` |
| Codespaces links | `script/setup-codespace` | `script/setup-codespace` |

Per-Mac files stay out of the repository:

- `~/.config/fish/local_env.fish` holds Fish environment variables. Copy `home/.config/fish/local_env.fish.example` to start.
- `~/.apm-work/apm.yml` lists work skills and servers. `mise run skills` installs it too.
- `~/.config/1Password/ssh/agent.toml` selects SSH keys outside 1Password's default vaults. Copy `templates/1password-ssh-agent.toml.example` to start.
- `~/.ssh/config.d/<name>` holds per-host SSH config. Copy `templates/ssh-config.example` to start.

### Development

Run `mise trust` in the repository once on each Mac. Then run `mise run test` for shellcheck and the Codespaces tests, and `mise run lint` for fish syntax and Lua formatting.

Implementation details and contributor guidance are in [AGENTS.md](AGENTS.md).

## Authors and acknowledgment

Thanks to...

* [Zach Holman](https://github.com/holman/dotfiles)
* [Jason Long](https://github.com/jasonlong/dotfiles)
* [Wynn Netherland](https://github.com/pengwynn/dotfiles)
* [Brooks Swinnerton](https://github.com/bswinnerton/dotfiles)

## License

[ISC](LICENSE)
