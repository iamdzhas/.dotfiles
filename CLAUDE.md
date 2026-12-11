# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## How the repo is wired

- `install.sh` symlinks `zsh/.zshrc` → `~/.zshrc`, `tmux/.tmux.conf` → `~/.tmux.conf` and `nvim/` → `~/.config/nvim`. Edits here are live on this machine immediately; a broken `.zshrc` breaks every new terminal, because `.zshrc` ends by `exec`-ing into tmux.
- Targets: this Ubuntu GNOME desktop and Debian/Ubuntu servers set up with `install.sh`. Configs must work on both (e.g. guard desktop-only tools with `command -v`/`[ -f ]` checks, as the existing `.zshrc` does).
- The repo is public: everything in tracked files and commit messages is public, and stays in git history even after removal. Keep out API keys, tokens, passwords, server IPs and hostnames, email addresses, client and project names. Put them in `~/.zshrc.local` (sourced from `.zshrc`, untracked).
- A pre-commit hook (`.git/hooks/pre-commit`) runs gitleaks on staged changes. If it blocks a commit, remove the secret from the change; never bypass it with `--no-verify`.
- `dot_gitignore` is an inactive leftover; the repo has no working `.gitignore`.

## install.sh

- Must stay idempotent: every step checks before installing, so re-running it on a configured machine is safe.
- Runs as root (no sudo) or as a regular user with sudo: use `$SUDO`, never bare `sudo`.
- When a config starts relying on a new tool or plugin, add its install step to `install.sh`.

## tmux

- Prefix is `Alt+Space` (`M-Space`). Requires tmux 3.2+.
- Every prefix binding on a Latin key has a twin on the Cyrillic key in the same physical position (`c`→`с`, `r`→`к`, `h`→`р`, …). Add the twin whenever you add or change a binding.

## Neovim

LazyVim starter. Lua is formatted by stylua (`nvim/stylua.toml`: 2 spaces, 120 columns). `nvim/lua/plugins/example.lua` is the disabled LazyVim example; put real plugin specs in new files.

## Checking changes

```sh
bash -n install.sh
zsh -n zsh/.zshrc
tmux source-file -n tmux/.tmux.conf   # parse only
nvim --headless +qa                   # nvim config loads
```

## Conventions

- Comments: match the language the file already uses (`.tmux.conf` is in Russian, `install.sh` in English).
- Commit messages: `<area>: <imperative summary>`, e.g. `tmux: switch prefix to Alt+Space`, `install.sh: make one-command server setup work`.
