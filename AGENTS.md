# AGENTS.md

Personal dotfiles for macOS and GitHub Codespaces.

- **macOS:** mise sets up the whole machine from `home/.config/mise/conf.d/bootstrap.toml`: Homebrew packages, dotfile links, the rendered git config, macOS defaults, a LaunchAgent, the login shell, and tools.
- **Codespaces:** `script/setup` links a few files and installs CLI tools with mise. mise is never activated there.

`home/` mirrors `$HOME` with real file names. Everything outside `home/` is never linked.

## Commands

Run `mise run test` after editing a script, and `mise run lint` after editing fish or Lua. The tasks live in the repo-root `mise.toml`; run `mise trust` once per Mac. CI runs the same tasks.

| Command | Purpose |
|---------|---------|
| `script/setup` | First run. In a Codespace it runs `setup-codespace`, then `install-codespace-tools`. On macOS it installs Homebrew and mise if missing, runs `brew update` because `homebrew_metadata` needs Homebrew 6.0.22 or newer, asks for the config environment, then runs `mise bootstrap -E <env> --prompt-vars` with `MISE_CONFIG_DIR` pointed at the repo, because `~/.config/mise` is not linked yet. A second run saves the environment with `--save-env`, which writes to `MISE_CONFIG_DIR`. |
| `mise bootstrap` | Apply everything. Safe to re-run, and also the recovery command. Hooks run every time, so it restarts Dock and SystemUIServer. It installs missing packages without upgrading any; the `brewup` abbreviation (`brew upgrade`) upgrades them. |
| `mise dot apply` | Apply only the dotfiles: links, the git config, `allowed_signers`, and the shared Claude Code settings. Run it after adding a file to `home/` or editing a template. |
| `mise bootstrap status`, `mise dot status` | Show what differs from the config. |
| `mise bootstrap packages apply` | Install packages after editing `[bootstrap.packages]`. `mise bootstrap packages prune --manager brew --dry-run` previews removals. |
| `mise vars prompt` | Ask for the per-Mac vars (`git_name`, `git_email`, `git_signingkey`, `github_user`) that have no saved answer. |

Don't test bootstrap in a sandbox with its own `MISE_DATA_DIR` while the real `~/.local/share/mise/shims` is on PATH. A `--dry-run` there installed Go, and the `go:` tools looped through the real shim until the Mac ran out of processes. Use `mise dot apply` in a sandbox, or `mise bootstrap --dry-run` against the real config.

## Dotfiles

- The repo can be cloned anywhere. `dotfiles.root` is a Tera template that resolves the link to `bootstrap.toml` and walks up to the repo. A plain relative path would resolve from the link in `~/.config/mise`, not from the repo. After moving the clone, run `script/setup` from the new path to relink everything.
- One group, `[dotfile_groups.home]`, links each file Git tracks in `home/` into `~` (`manifest = "git"`). Untracked files are never linked, so `.gitignore` is the only ignore list.
- The group creates real directories and links each file, so runtime writes such as `fish_variables` land in `$HOME`, not in the repo.
- Files that are rendered or merged, not linked, are `entries` of the group: the git config, `allowed_signers`, `~/.config/dotfiles/env`, and `~/.claude/settings.json`.
- mise refuses to replace a real file in the way. Move it aside or pass `--force`.
- Editing a linked file in `~` edits the repo copy, so `git diff` shows it at once.

To add a file, put it in `home/` under its real name, `git add` it, and run `mise dot apply`. Mark executables with `git update-index --chmod=+x`. A file reaches Codespaces only if `script/setup-codespace` links it.

To remove a file, `git rm` it and run `mise dot apply`. mise removes links whose source is gone, using its records in `$MISE_STATE_DIR/dotfiles/`; keep that directory.

### Claude Code settings

`~/.claude/settings.json` is merged, not linked, because Claude Code rewrites it. mise owns only the keys in `home/.claude/settings.json` and leaves every other key to each Mac. Objects deep-merge; arrays and other values are replaced.

- A shared key changed in Claude Code's UI reverts on the next `mise dot apply`. Change the template instead.
- Removing a key from the template does not remove it from the file.
- Keep hooks out of the template; per-Mac apps (Xirp, rex) install them. The shared `statusLine` undoes Xirp's wrapper on each apply.
- Work-only instructions go in untracked `~/.claude/rules/`.

Skills come from three places. Skills written here live in `home/.claude/skills/` and reach every Mac. `mise run skills` runs the global file task `home/.config/mise/tasks/skills`, which installs third-party skills with `gh skill`. `mise bootstrap` runs it through its `bootstrap` task. To add a skill, edit the script's list, and gate personal-only skills on `~/.config/dotfiles/env`. Rex and Xirp install their own skills, so leave those out. Work skills stay out of this public repo.

- The script skips a skill whose folder exists, so it never updates. Run `gh skill update --all` to update.
- It needs `gh auth login`; without it the script prints `⚠` and exits 0. Run `mise run skills` after signing in.

## Git identity

The git config is rendered into a real file, not linked, because VS Code Dev Containers copy `~/.config/git/config` verbatim and skip `[include]` ([vscode-remote-release#3331](https://github.com/microsoft/vscode-remote-release/issues/3331)).

- `home/.config/git/config` is a Tera template. `[user]` takes `{{ vars.git_name }}`, `{{ vars.git_email }}`, and `{{ vars.git_signingkey }}`, and `[github]` takes `{{ vars.github_user }}`; keep `{{`, `{%`, and `{#` out of the rest of the file. Edit it, then run `mise dot apply`. Never edit `~/.config/git/config`.
- `git_name`, `git_email`, `git_signingkey`, and `github_user` are mise vars, saved per Mac in `$MISE_STATE_DIR/vars.toml`. Change one with `mise vars git_email=...`, then `mise dot apply`. The signing key is an SSH public key, and mise does not validate it.
- `home/.config/local/git/allowed_signers` renders the same vars so Git can verify its own signatures.
- `home/.config/git/config.darwin` is linked and `[include]`d. It turns on commit signing and sets the `gh auth git-credential` helper and 1Password's `op-ssh-sign`. Keep signing and these Mac paths out of the template, because Dev Containers copy it.
- `home/.ssh/config` points `IdentityAgent` at 1Password and includes `~/.ssh/config.d/*`. Per-host SSH config goes there, never in `home/`. Starters are in `templates/`.

In Codespaces, `script/setup-codespace` writes a git config with only the template's aliases, the diff-so-fancy pager, and `color.diff*`. The Codespace supplies identity, signing, and credentials.

## Codespaces

- `script/setup` touches `~/.local/state/gh-csd/setup-ready` after `setup-codespace` and `setup-complete` after `install-codespace-tools`. The `gh csd` extension watches both.
- `script/setup-codespace` adds one line to `~/.bashrc` and `~/.zshrc` that sources `codespaces/shellrc`. Keep `shellrc` valid in both bash and zsh. Per-Codespace overrides go in `~/.shellrc.local`.
- `script/install-codespace-tools` installs mise to `~/.local/share/dotfiles/mise`, off `PATH`, so project scripts cannot run it. It installs `codespaces/mise.toml` and links every executable in each tool's bin directory into `~/.local/share/dotfiles/bin`. Keep language runtimes out, so rbenv, the image's runtimes, and project `.tool-versions` files stay in charge.
- `shellrc` puts that directory first on `PATH`, so these versions win over older copies in the image, such as an nvim too old for LazyVim or an fzf without `--popup`. Runtimes are not in it, so the image's stay in charge.
- Plugin failures print a `⚠` line and do not fail the script, because plugins also install on first launch. CI fails on them.
- The supported floor is Ubuntu 24.04, because tree-sitter's prebuilt CLI needs its glibc (2.39).
- Codespaces get no fish, Starship, Homebrew, or Claude Code files, and no language servers, so `lsp.lua` attaches fewer servers there.

Shell features usually need both `config.fish` and `codespaces/shellrc`. Per-host values go in Codespaces secrets, or on macOS in `~/.config/fish/local_env.fish`.

## CI

`.github/workflows/ci.yml` runs `mise run test` and `mise run lint`, plus two jobs:

- **`dotfiles`** runs `mise dot apply` into a throwaway `HOME` and fails on any `WARN` line, because mise only warns when it ignores an entry or group.
- **`codespace-tools`** runs both Codespaces scripts on `ubuntu:24.04`.

Notes:

- shellcheck and stylua come from the repo's `mise.toml`, so CI and every Mac run the same version.
- stylua is pinned in both the repo's `mise.toml` (for CI) and `home/.config/mise/config.toml` (for Neovim). Bump both together; `script/test` fails when they differ. A new stylua major version may reformat files; commit the reflow in the same change.
- To add a validator, add a `lint:*` task that finds files with `git ls-files`. `lint` depends on `lint:*`, so `mise run lint` and CI pick it up.
- CI checks only the dotfiles part of `bootstrap.toml`. Run `mise bootstrap --dry-run` on a Mac after editing the rest.

## Tools: mise or Homebrew

mise owns language runtimes, every tool Neovim invokes, and tools Homebrew does not have (`npm:cf`). Declare those in `home/.config/mise/config.toml`; Mason is disabled, so a server missing from mise never attaches. Everything else goes in `[bootstrap.packages]` in `bootstrap.toml` as `brew:` or `brew-cask:` entries, because Homebrew can't see tools that mise installs.

- **Packages:** mise installs missing formulae and casks without running `brew`. `homebrew_metadata = true` makes it write Homebrew's records, so `brew list`, `brew upgrade`, and `brew uninstall` see them, and Homebrew owns upgrades. Removing an entry uninstalls nothing; `prune` also removes formulae installed by hand, so always pass `--dry-run` first.

- **Per-Mac packages** take `env = "personal"`. Each Mac saves its mise config environment with `mise bootstrap -E <env> --save-env`, in `~/.config/mise/miserc.local.toml`, and `mise dot apply` renders it into `~/.config/dotfiles/env` for the skills task. A Mac set to `work` skips those packages.
- **`ruby-lsp`** comes from a `postinstall` hook on `ruby`, because the `gem` backend's isolated `GEM_HOME` can't see `ruby-lsp-rails`. Reinstalling ruby with `--force` discards hand-installed gems.
- **PATH order:** `config.fish` activates `~/.local/bin/mise` after the Homebrew block, so in fish a mise tool wins. In GUI apps and other shells the Homebrew copy wins. Debug with `mise which <tool>` and `type -a <tool>`. mise's `rust` puts `~/.cargo/bin` first, so a `cargo install`ed binary can shadow a mise pin.

## Neovim

LazyVim base in `home/.config/nvim/`, with language servers and formatters configured in `lua/plugins/lsp.lua` under `opts.servers`. The `ensure_installed` lists in LazyVim extras do nothing; declare those tools in mise.

- Toggle extras with `:LazyExtras` and commit `lazyvim.json`.
- `lazy-lock.json` is gitignored so mise never links it. Plugin versions are not pinned.
- `dropbar.nvim` (`lua/plugins/ui.lua`) builds winbar breadcrumbs from `queries/<lang>/outline.scm`, copied from Zed. Add an outline query to give a language breadcrumbs.

These choices are intentional:

- Leader is `,`, set in `lua/config/options.lua` because LazyVim's options would override an earlier value.
- Absolute line numbers and `cmdheight = 0`.
- Catppuccin: Mocha in dark mode, Latte in light mode.
- vim-dirvish as the file explorer. neo-tree, bufferline, friendly-snippets, and Mason are disabled in `lua/plugins/disabled.lua`.
- vim-surround, not mini.surround.
- `harper_ls` and `setlocal spell` share `spell/en.utf-8.add`.
- Formatting is LazyVim's default `conform.nvim` setup.

## Fish

`home/.config/fish/` holds `config.fish` and `functions/`, one function per file. `conf.d/` is not tracked.

- There is no fisher. `[bootstrap.repos]` clones fzf.fish to `~/.local/share/fzf.fish` at a pinned tag, and `config.fish` loads it. To update, bump `ref` and run `mise bootstrap repos apply`.
- Keep the hand-written Homebrew block in `config.fish`. `eval (brew shellenv)` would add a subprocess to every shell start.

## tmux

Prefix `Ctrl-f`, base index 1, vi copy mode, TPM plugins. Catppuccin follows the terminal's appearance through the `client-dark-theme` and `client-light-theme` hooks. On macOS, `[bootstrap.repos]` clones TPM and a `post-tools` hook installs missing tmux and Neovim plugins. Codespaces clone TPM from `[bootstrap.repos]` in `codespaces/mise.toml`; bump its `ref` with the macOS one; `script/test` fails when they differ. Updates stay manual: `prefix + U` and `:Lazy sync`.

## macOS settings

`bootstrap.toml` sets the Lock Screen hot corner, Caps Lock → Control (a LaunchAgent named `dev.mise.keyboard-remapping`), and fish as the login shell. The screenshot folder is set by the `pre-defaults` hook, because mise writes `defaults` values without `~` expansion.

## Dev focus

Ruby and Rails first (Sorbet, ruby-lsp, RuboCop, vim-rails, pry), then Go, Lua, Node, and Rust. Their tools come from mise.
