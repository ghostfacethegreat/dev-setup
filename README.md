# dev-setup

My macOS development environment as code: shell, editor, terminal, tmux, git and the CLI tools I use every day. One command reproduces it on a fresh machine.

## One-command install

```sh
curl -fsSL https://raw.githubusercontent.com/ghostfacethegreat/dev-setup/main/install.sh | bash
```

Or from a checkout:

```sh
git clone https://github.com/ghostfacethegreat/dev-setup.git ~/.dev-setup
~/.dev-setup/install.sh
```

The installer is idempotent and safe to re-run. Anything it replaces is moved to `~/.dev-setup-backup/<timestamp>/` first.

## What you get

- **Shell** - zsh + Oh My Zsh, starship prompt, atuin history, zoxide, mise, fzf, autosuggestions and syntax highlighting.
- **Editor** - a dependency-free Neovim config (numbers, clipboard, sensible splits, custom violet theme).
- **Terminal & multiplexer** - Ghostty config and tmux with a `Ctrl-a` prefix and TPM plugins.
- **Git** - global config and attributes.
- **Tools** - neovim, tmux, ripgrep, fd, eza, bat, lazygit, git-delta, ffmpeg, yt-dlp, node, go, Python, PostgreSQL and more, installed through the [Brewfile](Brewfile).
- **Font** - JetBrains Mono Nerd Font.

## Repository layout

```
install.sh              one-command installer (self-bootstrapping)
Brewfile                Homebrew formulae and casks
dotfiles/
  zsh/                  .zshrc, .zprofile, .zshenv, shell.zsh
  git/                  .gitconfig, .gitattributes
  nvim/                 Neovim config
  tmux/.tmux.conf       tmux config
  starship/             prompt + themes
  ghostty/config        terminal
  atuin/config.toml     shell history
  sesh/sesh.toml        tmux session picker
  workmux/config.yaml   git worktree + agent workflow
```

## Customizing

- Edit dotfiles in this repo and re-run `./install.sh` to relink.
- Personal, machine-only shell tweaks go in `~/.config/zsh/overrides.zsh` - the installer never touches that file.
- Comment out Brewfile entries you don't want before installing.

## What is intentionally not here

- Secrets, API keys, SSH keys, tokens or credentials of any kind.
- Application state from tools like opencode, Claude Code, Cursor or GitHub CLI (`gh auth login` re-creates it).
- GUI app preferences.

## Requirements

- macOS (Apple Silicon paths are assumed; Intel Homebrew works too).
- Internet access for Homebrew, Oh My Zsh and tmux plugins.
- Your password may be requested by Homebrew and `chsh`.

## Local test

```sh
HOME=$(mktemp -d) ./install.sh --no-brew --no-extras
```
