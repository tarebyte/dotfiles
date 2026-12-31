# ~/

[![CI](https://github.com/tarebyte/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/tarebyte/dotfiles/actions/workflows/ci.yml)

My dotfiles for macOS and GitHub Codespaces. Mac setup uses [mise](https://mise.jdx.dev/).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/screenshot-dark.png">
  <source media="(prefers-color-scheme: light)" srcset=".github/screenshot-light.png">
  <img alt="tmux and Neovim editing Ruby" src=".github/screenshot-dark.png">
</picture>

## Setup

### macOS

On Apple Silicon, install the Xcode Command Line Tools and set up the
1Password SSH agent for Git signing.

```sh
git clone https://github.com/tarebyte/dotfiles ~/src/tarebyte/dotfiles
cd ~/src/tarebyte/dotfiles
./script/setup
```

Setup installs Homebrew and mise, asks for your Git identity and a
`personal` or `work` profile, sets macOS preferences, and makes fish your
login shell. Open a new terminal and run `gh auth login`.

### Codespaces

Select this repo in your [Codespaces dotfiles settings](https://docs.github.com/en/codespaces/customizing-your-codespace/personalizing-codespaces-for-your-account#dotfiles).
New Codespaces run `script/setup`. This repo supports Ubuntu 24.04 and later.

## Usage

- `mise dot apply` applies dotfile changes. Use `git add` for new files under `home/`.
- `mise bootstrap packages apply` installs missing Homebrew packages.
- `mise bootstrap` reapplies the full Mac setup.

See [AGENTS.md](AGENTS.md) for the repo layout, customization, and tests.

## Thanks

* [Zach Holman](https://github.com/holman/dotfiles)
* [Jason Long](https://github.com/jasonlong/dotfiles)
* [Wynn Netherland](https://github.com/pengwynn/dotfiles)
* [Brooks Swinnerton](https://github.com/bswinnerton/dotfiles)

## License

[ISC](LICENSE)
