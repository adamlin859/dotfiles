#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
OS="$(uname -s)"

echo "==> Installing dotfiles from $DOTFILES"
echo "==> Detected OS: $OS"

# --- Package installation ---

if [[ "$OS" == "Darwin" ]]; then
  if ! command -v brew &>/dev/null; then
    echo "==> Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  echo "==> Installing Brew packages..."
  brew bundle --file="$DOTFILES/Brewfile"

  # zellij via cargo on mac
  if ! command -v zellij &>/dev/null; then
    echo "==> Installing zellij via cargo..."
    cargo install zellij
  fi

elif [[ "$OS" == "Linux" ]]; then
  echo "==> Installing packages via apt..."
  sudo apt update
  sudo apt install -y zsh git curl jq tmux fd-find ripgrep fzf

  # Install Homebrew on Linux (for tools not in apt)
  if ! command -v brew &>/dev/null; then
    echo "==> Installing Homebrew (Linuxbrew)..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  fi

  echo "==> Installing remaining tools via brew..."
  brew install lazygit lsd neovim uv yazi zoxide gh

  # starship
  if ! command -v starship &>/dev/null; then
    echo "==> Installing starship..."
    curl -sS https://starship.rs/install.sh | sh -s -- -y
  fi

  # zellij
  if ! command -v zellij &>/dev/null; then
    echo "==> Installing zellij..."
    ZELLIJ_VERSION=$(curl -s https://api.github.com/repos/zellij-org/zellij/releases/latest | jq -r .tag_name)
    curl -Lo /tmp/zellij.tar.gz "https://github.com/zellij-org/zellij/releases/download/${ZELLIJ_VERSION}/zellij-x86_64-unknown-linux-musl.tar.gz"
    sudo tar -xzf /tmp/zellij.tar.gz -C /usr/local/bin
    rm /tmp/zellij.tar.gz
    echo "    Installed zellij ${ZELLIJ_VERSION}"
  fi
fi

# --- Symlink configs ---

echo "==> Symlinking configs..."

# zsh
ln -sf "$DOTFILES/zshrc" "$HOME/.zshrc"
echo "    ~/.zshrc -> $DOTFILES/zshrc"

# starship
mkdir -p "$HOME/.config"
ln -sf "$DOTFILES/starship.toml" "$HOME/.config/starship.toml"
echo "    ~/.config/starship.toml -> $DOTFILES/starship.toml"

# zellij
mkdir -p "$HOME/.config/zellij"
ln -sf "$DOTFILES/zellij/config.kdl" "$HOME/.config/zellij/config.kdl"
echo "    ~/.config/zellij/config.kdl -> $DOTFILES/zellij/config.kdl"

# --- Claude Code ---

mkdir -p "$HOME/.claude"
ln -sf "$DOTFILES/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
echo "    ~/.claude/CLAUDE.md -> $DOTFILES/claude/CLAUDE.md"

if [[ "$OS" == "Darwin" ]]; then
  ln -sf "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json"
else
  ln -sf "$DOTFILES/claude/settings.linux.json" "$HOME/.claude/settings.json"
fi
echo "    ~/.claude/settings.json -> $DOTFILES/claude/settings*.json"

# --- Nerd Font (needed for starship/lsd icons) ---

if [[ "$OS" == "Linux" ]]; then
  FONT_DIR="$HOME/.local/share/fonts"
  if [ ! -f "$FONT_DIR/HackNerdFont-Regular.ttf" ]; then
    echo "==> Installing Hack Nerd Font..."
    mkdir -p "$FONT_DIR"
    curl -Lo /tmp/Hack.zip "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.zip"
    unzip -o /tmp/Hack.zip -d "$FONT_DIR"
    rm /tmp/Hack.zip
    fc-cache -fv "$FONT_DIR" 2>/dev/null || true
  fi
fi

echo ""
echo "==> Done! Restart your shell or run: exec zsh"
