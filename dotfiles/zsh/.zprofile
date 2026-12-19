# Homebrew (Apple Silicon).
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
[[ -x /usr/local/bin/brew ]] && eval "$(/usr/local/bin/brew shellenv)"

# Python user scripts (pipx / pip --user).
export PATH="$HOME/.local/bin:$PATH"
