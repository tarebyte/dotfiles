# AGENTS.md

Personal dotfiles. On macOS, **mise** sets up the whole machine from `home/.config/mise/conf.d/bootstrap.toml`: Homebrew packages (through `brew bundle`), dotfile links, the rendered git config, macOS defaults, a LaunchAgent, the login shell, and tools. `home/` mirrors `$HOME`, and files use their real names (no `dot_` prefix). Everything else (`script/`, `templates/`, `codespaces/`, repo docs) sits outside `home/` and is never linked.

The repo must be cloned at `~/src/tarebyte/dotfiles`, the path in `dotfiles.root`; nothing depends on the macOS username. `bootstrap.toml` is itself linked into `~/.config/mise`, and mise resolves relative `source` paths from the link, not from the repo. So `dotfiles.root` points at the clone, and nothing names a `source`. One dotfile group, `[dotfile_groups.home]`, deploys `home/` into `~`. The template and merged files (`.config/git/config`, `.config/local/git/allowed_signers`, `.claude/settings.json`) sit in `home/` too, as `entries` of the group, which cuts them out of its links.

Codespaces use mise only to install CLI tools, and never activate it. `script/setup-codespace` links a few files from `home/` (Neovim, tmux, git ignore, ctags), writes a git config with only the template's aliases and diff-so-fancy, and makes bash and zsh source `codespaces/shellrc`. Codespaces get no fish, Starship, or Claude Code files.

## Commands

Run `mise run test` after any script edit, and `mise run lint` after editing fish or Lua. The tasks live in the repo-root `mise.toml` (not linked; `mise trust` it once per Mac), and CI runs the same ones.

| Command | Purpose |
|---------|---------|
| `script/setup` | First-time entry point. In a Codespace it runs `setup-codespace`, `install-codespace-tools`, and `sync-codespace-plugins`. On macOS it installs Homebrew and mise if missing, then runs `mise bootstrap --prompt-vars` with `MISE_CONFIG_DIR` pointed at the repo, because `~/.config/mise` is not linked yet. Other platforms exit with an error. |
| `mise bootstrap` | macOS. Apply everything in `bootstrap.toml` and `config.toml`. Safe to re-run; it is also the recovery command. Hooks run every time, so it restarts Dock and SystemUIServer. |
| `mise dot apply` | Apply only the dotfiles group: links, the git config, `allowed_signers`, and the shared Claude settings keys. Run it after adding a file to `home/` or editing a template. |
| `mise bootstrap status` / `mise dot status` | Show what differs from the config. |
| `brew bundle --global` | Install Homebrew packages after editing `home/.config/homebrew/Brewfile`; fish sets `HOMEBREW_BUNDLE_FILE_GLOBAL` to it (not `XDG_CONFIG_HOME`, which would move lazygit's config). `mise bootstrap` runs `brew bundle --file ~/.config/homebrew/Brewfile` in a `pre-user` hook, because fish has not set the variable on a first run. `brew bundle cleanup --global` previews removals of undeclared packages; `--force` removes them. |
| `mise vars prompt` | Ask for the per-Mac git email and signing key if they have no saved answer. |
| `mise run test` | Runs `script/test`: `shellcheck -x` on every script under `script/` (found via `git ls-files`), then the Codespaces functional tests. |
| `mise run lint` | `lint:fish` (`fish -n` on every tracked `.fish` file) and `lint:lua` (`stylua --check`). |
| `script/sync-codespace-plugins` | Re-sync Neovim and tmux plugins in a Codespace. |

Editing `~/.config/fish/config.fish` edits `home/.config/fish/config.fish` through its symlink, so `git diff` shows the change at once.

The group walks `home/`, not `~`, so it never reads `~/Library`. A `[dotfiles]` entry targeting `"~"` would walk all of `$HOME` (about 30 seconds). The group's default mode, `symlink-each`, creates real directories and links each file, so runtime writes such as `fish_variables` land in `$HOME`, not in the repo. `manifest = "git"` deploys only files Git tracks, so `.gitignore` is the only ignore list. mise refuses to replace a real file that is in the way; move it aside or pass `--force`.

**Don't test bootstrap in a sandbox with a separate `MISE_DATA_DIR` while your real `~/.local/share/mise/shims` is on PATH.** A `--dry-run` there installed Go, and the `go:` tools looped through the real shim until the Mac ran out of processes. Use `mise dot apply` in a sandbox, or `mise bootstrap --dry-run` against the real config.

### Scripts

Each script documents its own internals. Non-obvious points:

- In Codespaces `script/setup` touches `~/.local/state/gh-csd/setup-complete`, which the `gh csd` extension watches.
- `script/setup-codespace` links whole directories with `ln -sfn` and moves a real file in the way to `<path>.backup.<timestamp>`. It appends one line to `~/.bashrc` and `~/.zshrc` that sets `$DOTFILES` and sources `codespaces/shellrc`; the line is added only once. `codespaces/shellrc` must stay valid in both bash and zsh. Per-Codespace overrides go in `~/.shellrc.local`.
- `script/install-codespace-tools` writes the `gh csd` `setup-ready` marker first, then installs mise to `~/.local/bin` and runs `mise install` with `MISE_GLOBAL_CONFIG_FILE=codespaces/mise.toml`, from `$HOME` so no project config applies. It links each tool's binary into `~/.local/bin`. **mise is never activated and has no shims on PATH**, so rbenv, the image's runtimes, and project `.tool-versions` files are untouched; keep language runtimes out of `codespaces/mise.toml`. Ubuntu 22.04 is the glibc floor, so pick musl builds (`libc = "musl"`) where a glibc build needs more. tree-sitter has no musl build and falls back to `cargo install` when the prebuilt binary won't run; nvim-treesitter needs the `tree-sitter` CLI to build parsers. `tool_ready` (`script/lib/tool_ready.sh`, sourced by `install-codespace-tools`, `sync-codespace-plugins`, and `script/test`) requires a tool to be on PATH **and** to run.
- `script/sync-codespace-plugins` syncs plugin state (headless `Lazy! sync`, then a blocking nvim-treesitter `install()` of LazyVim's `ensure_installed` that fails on any missing parser, and TPM). It is separate from tool installation so it can be re-run alone.
- `script/test` runs each test in its own `mktemp` sandbox with a stubbed `$HOME`; nothing touches the real system.

### CI

`.github/workflows/ci.yml`:

- **`test`** — `mise run test`. The runner's preinstalled shellcheck is older than Homebrew's, so a local run is the stricter check.
- **`fish`** — `mise run lint:fish` (`xargs -n1`, so one bad file fails the job).
- **`lua`** — `mise run lint:lua`, with the stylua version taken from `home/.config/mise/config.toml` via `MISE_GLOBAL_CONFIG_FILE`; `MISE_TASK_RUN_AUTO_INSTALL=false` keeps `mise run` from installing the rest of that file. Moving that file requires updating CI. A new stylua major version may reformat files; run it locally and commit the reflow in the same change.
- **`dotfiles`** — `mise dot apply` into a throwaway `HOME`, with test vars and a link standing in for the clone path. Any `WARN` line fails the job, because mise only warns when it ignores an entry or group.
- **`codespace-tools`** — runs `install-codespace-tools` on `ubuntu:22.04` (cargo fallback for tree-sitter) and `ubuntu:24.04` (prebuilt), then checks that every tool runs.

The workflow sets `MISE_TRUSTED_CONFIG_PATHS` so mise runs the repo tasks. Lint tasks find their files with `git ls-files`, never hardcoded paths. Add a new validator as a `lint:*` task, add it to `lint`'s `depends`, and call it from CI. CI checks only the dotfiles part of `bootstrap.toml`; run `mise bootstrap --dry-run` on a Mac after editing the rest.

`license-year.yml` is a separate scheduled workflow that bumps the year in `LICENSE`.

## Git identity layout

Git config is the one dotfile that **isn't** symlinked. VS Code Dev Containers copy `~/.config/git/config` verbatim and don't follow `[include]` ([vscode-remote-release#3331](https://github.com/microsoft/vscode-remote-release/issues/3331)). So mise renders the template `home/.config/git/config` (`mode = "template"`) into one real file with aliases, colors, filters, and identity.

### Files

- `home/.config/git/config` — Tera template, rendered (not linked) to `~/.config/git/config`. `[user]` takes `{{ vars.git_email }}` and `{{ vars.git_signingkey }}`. It ends with `[include] path = ~/.config/git/config.darwin`. Avoid `{{`, `{%`, and `{#` elsewhere in it.
- `git_email` and `git_signingkey` — mise vars, asked for once per Mac and saved in `$MISE_STATE_DIR/vars.toml`, outside the repo. The signing key is an SSH public key; mise does not validate it.
- `~/.config/git/config` — generated real file. Don't edit it; `mise dot apply` overwrites it.
- `~/.config/local/git/allowed_signers` — rendered from `home/.config/local/git/allowed_signers` so Git can verify its own SSH signatures.
- `home/.config/git/config.darwin` — linked and `[include]`d. Sets the `gh auth git-credential` helper (one credential to rotate, not a second one in the keychain) and 1Password's `op-ssh-sign`. Keep it separate from the template: Dev Containers copy the main file, and these Mac paths don't exist there.
- `home/.ssh/config` — points `IdentityAgent` at 1Password. It includes `~/.ssh/config.d/*` before `Host *`; put per-host SSH config there (starter: `templates/ssh-config.example`), never in `home/`.
- `~/.config/1Password/ssh/agent.toml` — optional per-host key selection (starter: `templates/1password-ssh-agent.toml.example`).

**Codespaces:** `script/setup-codespace` writes `~/.config/git/config` with only the template's `[alias]` entries, `core.pager` and `interactive.diffFilter` for diff-so-fancy, and the `color.diff*` colors. The Codespace supplies identity (in `/etc/gitconfig`), signing, credentials, and every other setting. `~/.config/git/ignore` is still linked, because `gh-prepare` creates files it ignores.

### Edit flow

- **Alias, color, or filter:** edit `home/.config/git/config`, then `mise dot apply` on each Mac.
- **Email or signing key:** `mise vars git_email=...` or `mise vars git_signingkey=...`, then `mise dot apply`.
- **Different 1Password key per Mac:** set it in that Mac's `agent.toml` and `git_signingkey`, and register the key with the Git host.

## Architecture

### Folders

- **`home/`** — macOS: fish, nvim, mise (including `conf.d/bootstrap.toml`), starship, tmux, fzf, htop, ctags, dircolors, gemrc, pryrc, rubocop, `git/ignore`, `git/config.darwin`, `.ssh/config`, scripts in `.bin/`, and `.claude/` (`CLAUDE.md`, output styles, skills, `statusline.sh`). `script/setup-codespace` links a few of these into Codespaces.
- **`templates/`** — `.example` starters to copy by hand.
- **`codespaces/`** — `shellrc` (aliases and environment for bash and zsh), `bin/gh-prepare`, which `shellrc` puts on PATH, and `mise.toml`, the CLI tools `install-codespace-tools` installs.

`~/.claude/settings.json` is not linked, because Claude Code rewrites it. A `merge = true` edit entry owns only the keys in `home/.claude/settings.json` (output style, theme, model settings, plugins, marketplaces) and leaves every other key to each Mac. Objects deep-merge; arrays and other values are replaced. `statusLine` is shared and points at `~/.claude/statusline.sh`, so mise undoes Xirp's wrapper on each apply. Hooks are installed by per-Mac apps (Xirp, rex), so keep them out of the template. Removing a key from the template does not remove it from the file. A shared key changed in Claude Code's UI reverts on the next `mise dot apply`; put the change in the template instead. Work-only instructions go in untracked `~/.claude/rules/`.

### macOS settings

`bootstrap.toml` sets the Lock Screen hot corner, the screenshot folder, Caps Lock → Control (`[bootstrap.macos.launchd.agents]`, written as `dev.mise.keyboard-remapping`), and fish as the login shell. mise writes `defaults` values as written, with no `~` expansion, so the screenshot folder is set by the `pre-defaults` hook instead.

### Platforms

- **macOS** — fish + Starship + Homebrew + mise.
- **Codespaces** — bash or zsh, depending on the image. No Homebrew, and mise only installs tools. `install-codespace-tools` provides a smaller tool set and no language servers, so `lsp.lua` attaches fewer servers there. **Supported floor: Ubuntu 22.04**; 20.04's glibc can't run the prebuilt Neovim, which has no fallback.

Shell-level features usually need both `config.fish` and `codespaces/shellrc`. Per-host values go in Codespaces secrets, or on macOS in `~/.config/fish/local_env.fish` (copy the tracked `.example`).

Homebrew owns every package; mise does not install them, because mise-installed casks are invisible to Homebrew. Packages for only some Macs sit in an `if mise_env.include?("personal")` (or `"work"`) block in `home/.config/homebrew/Brewfile`. Each Mac selects its environment in an untracked `~/.config/mise/miserc.local.toml` (`env = ["personal"]`), which the Brewfile reads; `MISE_ENV=personal script/setup` writes it on a fresh Mac. A Mac without it skips those packages, and `brew bundle cleanup --force` there would uninstall them.

### Neovim — LazyVim base + manual LSP

Config lives in `home/.config/nvim/`. **Mason is disabled.** Language servers and formatters come from mise and are configured in `lua/plugins/lsp.lua` under `opts.servers`. The `ensure_installed` lists inside LazyVim extras do nothing, so declare any tool they want in mise.

- Extras are toggled with `:LazyExtras` and saved in `lazyvim.json`; commit that file.
- `lazy-lock.json` is gitignored on purpose (so mise never links it), so plugin versions are not pinned across machines.
- Breadcrumbs in the winbar come from `dropbar.nvim` (`lua/plugins/ui.lua`), using a custom source that runs `queries/<lang>/outline.scm` (copied from Zed). Add an outline query to give a language breadcrumbs.

Conventions (intentional — don't "fix"):
- Leader is `,`, set in `lua/config/options.lua` because LazyVim's options would override an earlier value.
- Absolute line numbers, `cmdheight = 0`.
- Theme: Catppuccin, Mocha in dark mode and Latte in light mode. tmux follows the terminal's appearance through `client-dark-theme` and `client-light-theme` hooks.
- File explorer: vim-dirvish; neo-tree, bufferline, and friendly-snippets are disabled in `lua/plugins/disabled.lua`.
- Surround: vim-surround, not mini.surround.
- `harper_ls` and `setlocal spell` share `spell/en.utf-8.add`. Add words in one place.
- Formatting is LazyVim's default `conform.nvim` setup.

### Fish

`home/.config/fish/`: `config.fish` and `functions/` (one function per file, named after it). `conf.d/` is not tracked.

- There is no fisher. The only plugin, fzf.fish, is cloned by `[bootstrap.repos]` to `~/.local/share/fzf.fish` at a pinned tag, and `config.fish` adds it to `fish_function_path` and sources its `conf.d`. To update it, bump `ref` and run `mise bootstrap repos apply`.

- `refresh_github_token` calls `env -u GH_TOKEN -u GITHUB_TOKEN gh auth token`. Some tools inject a narrow `GH_TOKEN` that would otherwise hide the keyring token, which has `read:packages`.
- **Don't replace the hand-written Homebrew env block in `config.fish` with `eval (brew shellenv)`.** It avoids a subprocess on every shell start.

### Tool provisioning (mise vs Homebrew)

The rule is **"does Neovim invoke it?"** If yes, declare it in `home/.config/mise/config.toml`; otherwise Homebrew (the Brewfile) is fine. Without Mason, a server missing from mise never attaches. Example: `lua-language-server` is in mise only; `shellcheck`, used only by `script/test`, is in Homebrew only.

- **`ruby-lsp`** is installed by a `postinstall` hook on `ruby`, not the `gem` backend, whose isolated `GEM_HOME` can't see `ruby-lsp-rails`. The hook runs only when ruby is installed, and `--force` reinstalling ruby discards hand-installed gems.
- **`tree-sitter` breaks the rule.** On macOS it comes from Homebrew (`tree-sitter`, `tree-sitter-cli` in the Brewfile). If you move it to mise, delete both lines in the same change, so only one copy is installed.
- `config.fish` activates `~/.local/bin/mise` by its exact path, after the Homebrew block, so in fish a mise tool comes before a brew copy on PATH. Where mise is not activated (GUI apps, other shells), the brew copy wins. `harper` is in both: the Brewfile's copy provides `harper-cli`.

Wrong tool version? Compare `mise which <tool>` with `type -a <tool>`. mise's `rust` puts `~/.cargo/bin` first, so a `cargo install`ed binary can shadow a mise pin, even through `mise exec`.

### Git / Tmux

- **Git** aliases: `co` checkout, `cor` fzf checkout, `cs` signed commit, `up` pull --rebase, plus `br`/`cp`/`st`. All in `home/.config/git/config`.
- **Tmux**: prefix `Ctrl-f`, base index 1, vim copy-mode, Catppuccin Mocha, TPM plugins. On macOS, `[bootstrap.repos]` clones TPM and a `post-tools` hook installs missing tmux and Neovim plugins; updates stay manual (`prefix + U`, `:Lazy sync`).

## Adding a file

1. Put it in `home/`. A file in `home/` reaches Codespaces only if `script/setup-codespace` links it. A file that must be rendered or merged, not linked, also needs an entry under `[dotfile_groups.home.entries]`.
2. Use the real filename. Mark executables with `git update-index --chmod=+x path`.
3. `git add` it, because mise links only files Git tracks, then run `mise dot apply`.

To track a file a tool wrote at runtime, move it into `home/`, `git add` it, and run `mise dot apply`. Git config is the exception: edit the template.

## Removing a file

`git rm` it and run `mise dot apply`. mise records the links it made in `$MISE_STATE_DIR/dotfiles/` and removes a link whose source is gone. Keep that directory.

## Dev focus

Ruby/Rails first (Sorbet, ruby-lsp, RuboCop, vim-rails, pry), then Go, Lua, Node, and Rust. All their tools come from mise.
