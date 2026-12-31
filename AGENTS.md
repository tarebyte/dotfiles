# AGENTS.md

Personal dotfiles for macOS and GitHub Codespaces.

- **macOS:** mise sets up the whole machine from `home/.config/mise/conf.d/bootstrap.toml`: Homebrew packages, dotfile links, the rendered git config, macOS defaults, a LaunchAgent, the login shell, and tools.
- **Codespaces:** `script/setup` links a few files and installs CLI tools with mise. mise is never activated there.

`home/` mirrors `$HOME` with real file names. Everything outside `home/` is never linked.

## Commands

Run `mise run test` after editing a script or a mise file task, and `mise run lint` after editing fish or Lua. The tasks live in the repo-root `mise.toml`; run `mise trust` once per Mac. CI runs the same tasks.

| Command | Purpose |
|---------|---------|
| `script/setup` | First run. Codespaces get links and tools; macOS gets Homebrew, mise, then `mise bootstrap`. |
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
- Files that are rendered or merged, not linked, are `entries` of the group: the git config, `allowed_signers`, and `~/.claude/settings.json`.
- mise refuses to replace a real file in the way. Move it aside or pass `--force`.
- Editing a linked file in `~` edits the repo copy, so `git diff` shows it at once.

To add a file, put it in `home/` under its real name, `git add` it, and run `mise dot apply`. Mark executables with `git update-index --chmod=+x`. A file reaches Codespaces only if `script/setup-codespace` links it.

To remove a file, `git rm` it and run `mise dot apply`. mise removes links whose source is gone, using its records in `$MISE_STATE_DIR/dotfiles/`; keep that directory.

### Claude Code settings

`home/.agents/AGENTS.md` holds the personal instructions for every agent. Claude Code, Codex, Copilot, OpenCode, and Pi each read it through a link at their own path. Edit that file, not the links.

`~/.claude/settings.json` is merged, not linked, because Claude Code rewrites it. mise owns only the keys in `home/.claude/settings.json` and leaves every other key to each Mac. Objects deep-merge; arrays and other values are replaced.

- A shared key changed in Claude Code's UI reverts on the next `mise dot apply`. Change the template instead.
- Removing a key from the template does not remove it from the file.
- Keep hooks out of the template; per-Mac apps (Xirp, rex) install them. The shared `statusLine` undoes Xirp's wrapper on each apply.
- Work-only instructions go in untracked `~/.claude/rules/`.
- Per-environment keys live in `home/.config/mise/claude/settings.<env>.json`, merged by `config.work.toml` or `config.personal.toml`. Personal Macs enable `ruby-lsp`; work Macs disable it, because `~/.apm-work/apm.yml` supplies the Ruby language server. Two merges must not set the same key, so keep these keys out of the shared template. On a new Mac, run `mise dot apply` twice: the first run links the env config, and the second merges it.

On work Macs, `~/.apm-work/apm.yml` sets the Ruby language server for Claude Code, Copilot, and OpenCode. In a repo with `.vscode/run-sorbet` it runs `home/.local/bin/sorbet-lsp`, which Neovim's `vscode_sorbet` server also runs on macOS; elsewhere it runs `ruby-lsp`, matching the `root_dir` logic in `lsp.lua`.

Skills, MCP servers, and the Go and Lua language servers come from APM, for Claude Code, Codex, Copilot, OpenCode, and Pi. `home/.apm/apm.yml` lists the personal ones. `mise run skills` runs the global file task `home/.config/mise/tasks/skills`, which installs that manifest and, on Macs that have one, `~/.apm-work/apm.yml`. `mise bootstrap` runs it through its `bootstrap` task. Work skills and servers stay out of this public repo, in `~/.apm-work`. Rex and Xirp install their own skills, so leave those out.

- Skills written here live in `skills/`, not `home/`, so that only APM writes `~/.claude/skills`. APM fetches them from GitHub, so a change reaches a Mac after a push and `apm update -g`.
- `~/.apm/apm.yml` is a link, so `apm install -g <package>` edits the repo's copy. Keep absolute paths out of it.
- Each Mac has its own untracked `apm.lock.yaml`. The first install takes the latest versions, and later ones keep them. Run `apm update -g` to update them, and `APM_HOME=~/.apm-work apm update -g` for work.
- APM copies skills to both `~/.agents/skills` and `~/.pi/agent/skills`, and Pi reads both. `home/.pi/agent/settings.json` hides the second copy, so Pi does not warn about every skill. mise merges that file, because Pi rewrites it. It also lists Pi's packages, so add shared ones there: an apply replaces the whole list.
- `home/.pi/agent/mcp.json` holds only Pi's GitHub server, because APM refuses headers that run a command. mise merges it into the file APM writes.
- Do not use `gh skill` for these folders. APM would treat its changes as edits.

## Git identity

The git config is rendered into a real file, not linked, because VS Code Dev Containers copy `~/.config/git/config` verbatim and skip `[include]` ([vscode-remote-release#3331](https://github.com/microsoft/vscode-remote-release/issues/3331)).

- `home/.config/git/config` is a Tera template. `[user]` takes `{{ vars.git_name }}`, `{{ vars.git_email }}`, and `{{ vars.git_signingkey }}`, and `[github]` takes `{{ vars.github_user }}`; keep `{{`, `{%`, and `{#` out of the rest of the file. Edit it, then run `mise dot apply`. Never edit `~/.config/git/config`.
- `git_name`, `git_email`, `git_signingkey`, and `github_user` are mise vars, saved per Mac in `$MISE_STATE_DIR/vars.toml`. Change one with `mise vars git_email=...`, then `mise dot apply`. The signing key is an SSH public key, and mise does not validate it.
- `home/.config/local/git/allowed_signers` renders the same vars so Git can verify its own signatures.
- `home/.config/git/config.darwin` is linked and `[include]`d. It turns on commit signing and sets the `gh auth git-credential` helper and 1Password's `op-ssh-sign`. Keep signing and these Mac paths out of the template, because Dev Containers copy it.
- `git maintenance register` and `git maintenance start` write `maintenance.repo` to `~/.config/git/config`, and the next `mise dot apply` deletes it. Register with `git maintenance register --config-file ~/.config/local/git/maintenance.gitconfig`. That file is per-Mac and untracked, and `config.darwin` includes it.
- `home/.ssh/config` points `IdentityAgent` at 1Password and includes `~/.ssh/config.d/*`. Per-host SSH config goes there, never in `home/`. Starters are in `templates/`.

In Codespaces, `script/setup-codespace` uses `git config --global` to apply the template's aliases, diff-so-fancy settings, and `color.diff*`. The Codespace supplies identity, signing, and credentials.

## Codespaces

- `script/setup-codespace` adds one line to `~/.bashrc` and `~/.zshrc` that sources `codespaces/shellrc`. Keep `shellrc` valid in both bash and zsh. Per-Codespace overrides go in `~/.shellrc.local`.
- Keep language runtimes out of `codespaces/mise.toml`, so rbenv, the image's runtimes, and project `.tool-versions` files stay in charge.
- The supported floor is Ubuntu 24.04, because tree-sitter's prebuilt CLI needs its glibc (2.39).
- Codespaces get no fish, Starship, Homebrew, or Claude Code files, and no language servers, so `lsp.lua` attaches fewer servers there.

Shell features usually need both `config.fish` and `codespaces/shellrc`. Per-host values go in Codespaces secrets, or on macOS in `~/.config/fish/local_env.fish`.

## CI

`.github/workflows/ci.yml` runs `mise run test`, `mise run lint`, `mise dot apply` into a throwaway `HOME`, and the Codespaces scripts on `ubuntu:24.04`.

- To add a validator, add a `lint:*` task that finds files with `git ls-files`. `lint` depends on `lint:*`, so `mise run lint` and CI pick it up.
- CI checks only the dotfiles part of `bootstrap.toml`. Run `mise bootstrap --dry-run` on a Mac after editing the rest.

## Pins

`script/test` fails when a pin differs between its two files. Bump both together:

- stylua: the repo-root `mise.toml` (for CI) and `home/.config/mise/config.toml` (for Neovim). A new major version may reformat files; commit the reflow in the same change.
- TPM `ref`: `[bootstrap.repos]` in `bootstrap.toml` and in `codespaces/mise.toml`.

## Tools: mise or Homebrew

mise owns language runtimes, every tool Neovim invokes, and tools Homebrew does not have (`npm:cf`). Declare those in `home/.config/mise/config.toml`. Mason is disabled, so the `ensure_installed` lists in LazyVim extras do nothing and a server missing from mise never attaches. Everything else goes in `[bootstrap.packages]` in `bootstrap.toml` as `brew:` or `brew-cask:` entries, because Homebrew can't see tools that mise installs.

- **Packages:** mise installs missing formulae and casks without running `brew`. `homebrew_metadata = true` makes it write Homebrew's records, so `brew list`, `brew upgrade`, and `brew uninstall` see them, and Homebrew owns upgrades. Removing an entry uninstalls nothing; `prune` also removes formulae installed by hand, so always pass `--dry-run` first.

- **Per-Mac packages** take `env = "personal"`. Each Mac saves its mise config environment with `mise bootstrap -E <env> --save-env`, in `~/.config/mise/miserc.local.toml`. A Mac set to `work` skips those packages.
- **`ruby-lsp`** comes from a `postinstall` hook on `ruby`, because the `gem` backend's isolated `GEM_HOME` can't see `ruby-lsp-rails`. Reinstalling ruby with `--force` discards hand-installed gems.
- **PATH order:** `config.fish` activates `~/.local/bin/mise` after the Homebrew block, so in fish a mise tool wins. In GUI apps and other shells the Homebrew copy wins. Debug with `mise which <tool>` and `type -a <tool>`. mise's `rust` puts `~/.cargo/bin` first, so a `cargo install`ed binary can shadow a mise pin.

## Neovim

LazyVim base in `home/.config/nvim/`, with language servers and formatters configured in `lua/plugins/lsp.lua` under `opts.servers`.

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

Prefix `Ctrl-f`, base index 1, vi copy mode, TPM plugins. Catppuccin follows the terminal's appearance through the `client-dark-theme` and `client-light-theme` hooks. On macOS, `[bootstrap.repos]` clones TPM and a `post-tools` hook installs missing tmux and Neovim plugins. Codespaces clone TPM from `[bootstrap.repos]` in `codespaces/mise.toml`. Updates stay manual: `prefix + U` and `:Lazy sync`.
