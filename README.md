<div align="center">

# ◆ dev-setup

**My entire macOS development environment, as code.**

One command turns a fresh Mac into my machine: shell, editor, terminal,
multiplexer, git and every CLI tool I use.

[![CI](https://github.com/ghostfacethegreat/dev-setup/actions/workflows/ci.yml/badge.svg)](https://github.com/ghostfacethegreat/dev-setup/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-a78bfa.svg)](LICENSE)
[![Platform: macOS](https://img.shields.io/badge/platform-macOS-1b1728.svg?logo=apple&logoColor=white)](#requirements)
[![Shell: zsh](https://img.shields.io/badge/shell-zsh-8b7cf6.svg)](dotfiles/zsh)
[![Editor: Neovim](https://img.shields.io/badge/editor-Neovim-86efac.svg?logo=neovim&logoColor=white)](dotfiles/nvim)

</div>

---

## Quick start

```sh
curl -fsSL https://raw.githubusercontent.com/ghostfacethegreat/dev-setup/main/install.sh | bash
```

Or clone it yourself:

```sh
git clone https://github.com/ghostfacethegreat/dev-setup.git ~/.dev-setup
~/.dev-setup/install.sh
```

The installer is **idempotent** - run it as often as you like. Anything it
replaces is moved to `~/.dev-setup-backup/<timestamp>/` first, never deleted.

```
  ◆ dev-setup 1.0.0
  macOS development environment, as code.

:: Installing packages from Brewfile
:: Linking dotfiles
✓  Dotfiles linked
✓  Done. Open a new terminal (or run: exec zsh).
```

## What's inside

| Area | What you get |
| --- | --- |
| **Shell** | zsh + Oh My Zsh, `starship` prompt, `atuin` history, `zoxide`, `mise`, `fzf`, autosuggestions, syntax highlighting |
| **Editor** | A dependency-free Neovim config with a hand-written violet theme, sensible options and leader keymaps |
| **Terminal** | Ghostty configuration (Catppuccin Mocha, JetBrains Mono Nerd Font) |
| **Multiplexer** | tmux with a `Ctrl-a` prefix, vi copy mode, resurrect/continuum and sessionx |
| **Git** | Global config, delta pager and sensible attributes |
| **Tooling** | neovim, tmux, ripgrep, fd, eza, bat, lazygit, ffmpeg, yt-dlp, node, go, Python, PostgreSQL and more via the [Brewfile](Brewfile) |
| **Font** | JetBrains Mono Nerd Font |

The visual language is consistent across everything: a violet / graphite /
lavender palette (the `ghost` theme), shared by the prompt, tmux status bar,
Neovim and fzf.

## Repository layout

```
dev-setup/
├── install.sh                 one-command installer / uninstaller
├── Brewfile                   Homebrew formulae and casks
├── dotfiles/
│   ├── zsh/                   .zshrc, .zprofile, .zshenv, shell.zsh
│   ├── git/                   .gitconfig, .gitattributes
│   ├── nvim/                  init.lua + lua/ghost/{options,keymaps,theme}
│   ├── tmux/                  .tmux.conf
│   ├── starship/              prompt + three themes
│   ├── ghostty/               terminal config
│   ├── atuin/                 shell history
│   ├── sesh/                  tmux session picker
│   └── workmux/               git worktree + agent workflow
└── .github/workflows/ci.yml    lint + install/uninstall smoke test
```

## Customizing

- Edit anything in `dotfiles/` and re-run `./install.sh` to relink.
- Machine-only shell tweaks go in `~/.config/zsh/overrides.zsh` - the installer
  never touches that file.
- Comment out Brewfile entries you don't want before installing.
- Pick a different prompt theme by pointing `~/.config/starship.toml` at one of
  `dotfiles/starship/themes/{ice,midnight,ultraviolet}.toml`.

## Uninstall

```sh
~/.dev-setup/install.sh --uninstall
```

Only symlinks created by the installer are removed. Backups stay
in `~/.dev-setup-backup/`.

## What is intentionally not here

- Secrets, API keys, SSH keys, tokens or credentials of any kind.
- Application state from tools like opencode, Claude Code, Cursor or the
  GitHub CLI (`gh auth login` re-creates it).
- GUI app preferences.

## Requirements

- macOS (Apple Silicon paths are assumed; Intel Homebrew is detected too).
- Internet access for Homebrew, Oh My Zsh and tmux plugins.
- Your password may be requested by Homebrew and `chsh`.

## License

[MIT](LICENSE) © 2026 Cai Johnson
