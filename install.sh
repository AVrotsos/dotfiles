#!/usr/bin/env bash
# Symlink dotfiles into $HOME and install tmux plugin manager.
# Safe to re-run: existing real files are backed up to <file>.bak.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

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

link zsh/.zshrc       "$HOME/.zshrc"
link zsh/.zshenv      "$HOME/.zshenv"
link zsh/.p10k.zsh    "$HOME/.p10k.zsh"
link tmux/.tmux.conf  "$HOME/.tmux.conf"
link git/.gitconfig   "$HOME/.gitconfig"
link git/config/ignore "$HOME/.config/git/ignore"
link nvim/.config/nvim "$HOME/.config/nvim"

if [[ ! -d $HOME/.tmux/plugins/tpm ]]; then
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  echo "tpm installed: start tmux and press prefix (C-a) + I to install plugins"
fi

if [[ $(uname) == Darwin ]] && ! command -v brew >/dev/null; then
  echo "note: Homebrew not found — install it from https://brew.sh"
fi
