# Packages for every machine. Installed by install.sh via `brew bundle`.
# Run by hand with: brew bundle --file=~/.dotfiles/Brewfile

# Core shell (z4h already provides fzf and direnv)
brew "tmux"
brew "zellij"
brew "neovim"
brew "git"
brew "ripgrep"
brew "fd"
brew "jq"
brew "tree"
brew "unzip"
brew "wget"
brew "fastfetch"

# Extras
brew "bat"
brew "eza"
brew "zoxide" # hooked into .zshrc
brew "lazygit"
brew "git-delta"   # git's pager; also lazygit's diff view
brew "difftastic"  # structural diffs: `git dft`, or `|` in lazygit
brew "btop"

# Dev
brew "node"
brew "uv"
brew "gh"
brew "just"
brew "pre-commit"
brew "poetry"
brew "transcrypt"

# Infra / ops
brew "ansible"
brew "ansible-lint"
brew "nmap"
brew "arp-scan"

# Media
brew "ffmpeg"

if OS.linux?
  brew "gcc" # Homebrew on Linux builds some formulae from source
end

if OS.mac?
  cask "font-meslo-lg-nerd-font" # glyphs for the p10k prompt
  cask "font-iosevka-nerd-font"  # Iosevka Nerd Font, plus its Mono and Propo variants
  cask "ghostty"
  cask "visual-studio-code"
  # cask "orbstack"        # Docker on the Mac; or "docker-desktop"
end
