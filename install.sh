#!/usr/bin/env bash
# Symlink dotfiles into $HOME, install packages and the tmux plugin manager.
# Safe to re-run: existing real files are backed up to <file>.bak.
#
# Usage: ./install.sh [--no-packages]
#   --no-packages  only (re)link dotfiles; skip apt, Homebrew and Claude Code.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

INSTALL_PACKAGES=1
for arg in "$@"; do
  case $arg in
    --no-packages) INSTALL_PACKAGES=0 ;;
    -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $arg" >&2; exit 1 ;;
  esac
done

link() {
  local src="$DOTFILES/$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -L $dest ]]; then
    rm "$dest"
  elif [[ -e $dest ]]; then
    echo "backing up $dest -> $dest.bak"
    mv "$dest" "$dest.bak"
  fi
  ln -s "$src" "$dest"
  echo "linked $dest -> $src"
}

# Linux: what Homebrew needs before it can install anything.
install_apt_prereqs() {
  command -v apt-get >/dev/null || return 0
  local pkgs=(build-essential procps curl file git zsh) missing=()
  for p in "${pkgs[@]}"; do
    dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p")
  done
  if (( ${#missing[@]} )); then
    echo "apt: installing ${missing[*]}"
    sudo apt-get update
    sudo apt-get install -y "${missing[@]}"
  fi
}

load_brew() {
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    if [[ -x $b ]]; then
      eval "$("$b" shellenv)"
      return 0
    fi
  done
  return 1
}

install_packages() {
  [[ $(uname) == Linux ]] && install_apt_prereqs

  if ! load_brew; then
    echo "installing Homebrew"
    NONINTERACTIVE=1 /bin/bash -c \
      "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    load_brew
  fi

  brew bundle --file="$DOTFILES/Brewfile" ||
    echo "warning: some Brewfile packages failed to install (see above)" >&2

  # Homebrew dropped gemini-cli; install it with npm (brew's node, no sudo).
  if ! command -v gemini >/dev/null || [[ $(command -v gemini) != "$(brew --prefix)"/* ]]; then
    echo "installing Gemini CLI"
    npm install -g @google/gemini-cli
  fi

  if ! command -v claude >/dev/null && [[ ! -x $HOME/.local/bin/claude ]]; then
    echo "installing Claude Code"
    curl -fsSL https://claude.ai/install.sh | bash
  fi
}

(( INSTALL_PACKAGES )) && install_packages

link zsh/.zshrc       "$HOME/.zshrc"
link zsh/.zshenv      "$HOME/.zshenv"
link zsh/.p10k.zsh    "$HOME/.p10k.zsh"
link tmux/.tmux.conf  "$HOME/.tmux.conf"
link git/.gitconfig   "$HOME/.gitconfig"
link git/config/ignore "$HOME/.config/git/ignore"
link nvim/.config/nvim "$HOME/.config/nvim"
link ghostty/config.ghostty "$HOME/.config/ghostty/config.ghostty"
link zellij/config.kdl "$HOME/.config/zellij/config.kdl"
link eza/theme.yml     "$HOME/.config/eza/theme.yml"
link btop/themes/catppuccin_mocha.theme "$HOME/.config/btop/themes/catppuccin_mocha.theme"

if [[ $(uname) == Darwin ]]; then
  link lazygit/config.yml "$HOME/Library/Application Support/lazygit/config.yml"
else
  link lazygit/config.yml "$HOME/.config/lazygit/config.yml"
fi

if [[ ! -d $HOME/.tmux/plugins/tpm ]]; then
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  echo "tpm installed: start tmux and press prefix (C-a) + I to install plugins"
fi

# Catppuccin theme for tmux, pinned to a release (loaded by .tmux.conf).
CTP_TMUX="$HOME/.config/tmux/plugins/catppuccin/tmux"
if [[ ! -d $CTP_TMUX ]]; then
  git -c advice.detachedHead=false clone -q -b v2.3.2 https://github.com/catppuccin/tmux.git "$CTP_TMUX"
fi

# btop rewrites btop.conf itself, so set the theme line instead of linking the file.
BTOP_CONF="$HOME/.config/btop/btop.conf"
if [[ -f $BTOP_CONF ]] && grep -q '^color_theme' "$BTOP_CONF"; then
  sed -i.bak 's|^color_theme = .*|color_theme = "catppuccin_mocha"|' "$BTOP_CONF" && rm -f "$BTOP_CONF.bak"
else
  echo 'color_theme = "catppuccin_mocha"' >> "$BTOP_CONF"
fi
