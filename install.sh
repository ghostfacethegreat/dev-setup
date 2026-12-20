#!/usr/bin/env bash
# dev-setup -- one-command installer for my macOS development environment.
#
#   curl -fsSL https://raw.githubusercontent.com/ghostfacethegreat/dev-setup/main/install.sh | bash
#
# or from a checkout:
#
#   ./install.sh            install / update
#   ./install.sh --uninstall
#
# Idempotent: safe to re-run. Existing files are backed up, never deleted.
set -euo pipefail

VERSION="1.0.0"
REPO_URL="${DEV_SETUP_REPO:-https://github.com/ghostfacethegreat/dev-setup.git}"
INSTALL_DIR="${DEV_SETUP_DIR:-$HOME/.dev-setup}"
BACKUP_ROOT="$HOME/.dev-setup-backup"

MODE="install"
SKIP_BREW=0
SKIP_EXTRAS=0

usage() {
  cat <<'EOF'
Usage: install.sh [options]

  (no options)   install or update the setup
  --uninstall    remove symlinks created by this installer
  --no-brew      skip Homebrew installation and `brew bundle`
  --no-extras    skip Oh My Zsh and tmux plugin setup (offline/testing)
  -V, --version  print the version
  -h, --help     show this help
EOF
}

for arg in "$@"; do
  case "$arg" in
    --uninstall) MODE="uninstall" ;;
    --no-brew)   SKIP_BREW=1 ;;
    --no-extras) SKIP_EXTRAS=1 ;;
    -V|--version) echo "dev-setup $VERSION"; exit 0 ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage; exit 1 ;;
  esac
done

say()  { printf '\033[1;35m::\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m✓\033[0m  %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }

banner() {
  printf '\n\033[1;35m  ◆ dev-setup\033[0m \033[2m%s\033[0m\n' "$VERSION"
  printf '  \033[2mmacOS development environment, as code.\033[0m\n\n'
}

# --- Locate the checkout (bootstrap it when piped from curl) ---------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [[ -z "$SCRIPT_DIR" || ! -f "$SCRIPT_DIR/Brewfile" ]]; then
  command -v git >/dev/null 2>&1 || { warn "git is required to bootstrap this install."; exit 1; }
  if [[ -d "$INSTALL_DIR/.git" ]]; then
    say "Updating $INSTALL_DIR"
    git -C "$INSTALL_DIR" pull --ff-only
  else
    say "Cloning dev-setup into $INSTALL_DIR"
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
  fi
  exec "$INSTALL_DIR/install.sh" "$@"
fi
DOTFILES="$SCRIPT_DIR/dotfiles"

# source inside the repo -> target on disk
LINKS=(
  "zsh/.zshrc:$HOME/.zshrc"
  "zsh/.zprofile:$HOME/.zprofile"
  "zsh/.zshenv:$HOME/.zshenv"
  "zsh/shell.zsh:$HOME/.config/zsh/shell.zsh"
  "git/.gitconfig:$HOME/.gitconfig"
  "git/.gitattributes:$HOME/.gitattributes"
  "tmux/.tmux.conf:$HOME/.tmux.conf"
  "nvim:$HOME/.config/nvim"
  "starship:$HOME/.config/starship"
  "ghostty/config:$HOME/.config/ghostty/config"
  "atuin/config.toml:$HOME/.config/atuin/config.toml"
  "sesh/sesh.toml:$HOME/.config/sesh/sesh.toml"
  "workmux/config.yaml:$HOME/.config/workmux/config.yaml"
)

uninstall() {
  banner
  say "Removing symlinks managed by dev-setup"
  for entry in "${LINKS[@]}"; do
    src="$DOTFILES/${entry%%:*}"
    dst="${entry#*:}"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
      rm "$dst"
      ok "Removed $dst"
    fi
  done
  say "Backups are kept in $BACKUP_ROOT"
}

install() {
  banner
  if [[ "$(uname -s)" != "Darwin" ]]; then
    warn "This setup targets macOS; continuing anyway."
  fi

  # Homebrew ------------------------------------------------------------
  if [[ "$SKIP_BREW" -eq 0 ]]; then
    if ! command -v brew >/dev/null 2>&1; then
      say "Installing Homebrew"
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    if [[ -x /opt/homebrew/bin/brew ]]; then eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then eval "$(/usr/local/bin/brew shellenv)"; fi

    say "Installing packages from Brewfile"
    brew bundle --file "$SCRIPT_DIR/Brewfile" || warn "brew bundle had errors; review the output above."
  else
    say "Skipping Homebrew packages (--no-brew)"
  fi

  # Oh My Zsh -----------------------------------------------------------
  if [[ "$SKIP_EXTRAS" -eq 0 && ! -d "$HOME/.oh-my-zsh" ]]; then
    say "Installing Oh My Zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
      sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi

  # Dotfiles ------------------------------------------------------------
  say "Linking dotfiles"
  BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)"
  for entry in "${LINKS[@]}"; do
    src="$DOTFILES/${entry%%:*}"
    dst="${entry#*:}"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
      continue
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      mkdir -p "$BACKUP_DIR"
      mv "$dst" "$BACKUP_DIR/$(basename "$dst")"
      say "Backed up $dst -> $BACKUP_DIR/"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
  done
  ok "Dotfiles linked"

  # Tmux plugins --------------------------------------------------------
  if [[ "$SKIP_EXTRAS" -eq 0 ]] && command -v tmux >/dev/null 2>&1; then
    say "Installing tmux plugins"
    for plugin in tmux-plugins/tpm tmux-plugins/tmux-sensible tmux-plugins/tmux-resurrect \
                  tmux-plugins/tmux-continuum omerxx/tmux-sessionx omerxx/tmux-floax; do
      dir="$HOME/.tmux/plugins/${plugin#*/}"
      if [[ ! -d "$dir" ]]; then
        git clone --depth 1 "https://github.com/$plugin" "$dir" || warn "Could not clone $plugin"
      fi
    done
  fi

  # Default shell -------------------------------------------------------
  zsh_path="$(command -v zsh || true)"
  if [[ -n "$zsh_path" && "${SHELL:-}" != "$zsh_path" ]]; then
    say "Setting zsh as the login shell"
    chsh -s "$zsh_path" || warn "Could not change the login shell; run: chsh -s $zsh_path"
  fi

  echo
  ok "Done. Open a new terminal (or run: exec zsh)."
  if [[ -d "${BACKUP_DIR:-}" ]]; then
    say "Previous files were backed up to $BACKUP_DIR"
  fi
}

if [[ "$MODE" == "uninstall" ]]; then uninstall; else install; fi
