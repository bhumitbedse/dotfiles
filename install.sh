#!/bin/bash

set -euo pipefail

echo "--- Starting dotfiles installation (Ubuntu) ---"

# Update apt
sudo apt update && sudo apt upgrade -y

# Install Oh My Zsh
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    echo "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
   echo "✅ Oh My Zsh already installed"
fi

# Install zsh plugins via git
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-vi-mode" ]]; then
    git clone https://github.com/jeffreytse/zsh-vi-mode.git "$ZSH_CUSTOM/plugins/zsh-vi-mode"
fi

# Install packages via apt
echo "Installing apt packages..."
sudo apt install -y \
    stow \
    fzf \
    bat \
    ripgrep \
    tmux \
    neovim \
    starship \
    tree \
    git \
    mpd \
    fastfetch \
    fd-find \
    zoxide \
    tree-sitter \
    build-essential \
    lua5.4 \
    luarocks \
    sqlite3 \
    libsqlite3-dev \
    eza \
    xclip \
    ghostty \
    alacritty

# Note: bat is installed as 'batcat' on Ubuntu, create alias
if ! command -v bat &>/dev/null && command -v batcat &>/dev/null; then
    mkdir -p ~/.local/bin
    ln -sf /usr/bin/batcat ~/.local/bin/bat
fi

# Note: fd-find is installed as 'fdfind' on Ubuntu, create alias
if ! command -v fd &>/dev/null && command -v fdfind &>/dev/null; then
    mkdir -p ~/.local/bin
    ln -sf /usr/bin/fdfind ~/.local/bin/fd
fi

# Install lazygit
if ! command -v lazygit &>/dev/null; then
    echo "Installing lazygit..."
    LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')
    curl -Lo lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
    tar xf lazygit.tar.gz lazygit
    sudo install lazygit /usr/local/bin
    rm lazygit lazygit.tar.gz
fi

# Install nodejs and npm (if not already installed)
if ! command -v node &>/dev/null; then
    echo "Installing Node.js..."
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt install -y nodejs
fi

# Install nvm
if [[ ! -d "$HOME/.nvm" ]]; then
    echo "Installing nvm..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
fi

# Install fnm
if ! command -v fnm &>/dev/null; then
    echo "Installing fnm..."
    curl -fsSL https://fnm.vercel.app/install | bash
fi

# Install atuin
if ! command -v atuin &>/dev/null; then
    echo "Installing atuin..."
    curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh
fi

# Install wezterm (not in apt, download .deb)
if ! command -v wezterm &>/dev/null; then
    echo "Installing WezTerm..."
    curl -Lo /tmp/wezterm.deb "https://github.com/wez/wezterm/releases/download/nightly/wezterm-nightly-ubuntu26.04.deb"
    sudo dpkg -i /tmp/wezterm.deb 2>/dev/null || sudo apt install -y -f
fi

# Install sesh
if ! command -v sesh &>/dev/null; then
    echo "Installing sesh..."
    curl -L -o sesh "https://github.com/joshmedeski/sesh/releases/latest/download/sesh-linux-amd64"
    chmod +x sesh
    sudo mv sesh /usr/local/bin/
fi

# Install tpm (Tmux Plugin Manager)
if [[ ! -d "$HOME/.config/tmux/.tmux/plugins/tpm" ]]; then
    echo "Installing Tmux Plugin Manager..."
    git clone https://github.com/tmux-plugins/tpm "$HOME/.config/tmux/.tmux/plugins/tpm"
fi

# Install fzf-git.sh
if [[ ! -f "$HOME/scripts/fzf-git.sh" ]]; then
    echo "Installing fzf-git.sh..."
    mkdir -p "$HOME/scripts"
    curl -o "$HOME/scripts/fzf-git.sh" https://raw.githubusercontent.com/junegunn/fzf-git.sh/main/fzf-git.sh
    chmod +x "$HOME/scripts/fzf-git.sh"
fi

# Install Nerd Fonts
echo "Installing Nerd Fonts..."
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"
if [[ ! -f "$FONT_DIR/JetBrainsMonoNerdFont-Regular.ttf" ]]; then
    curl -Lo /tmp/JetBrainsMono.zip "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/JetBrainsMono.zip"
    unzip -o /tmp/JetBrainsMono.zip -d "$FONT_DIR" 2>/dev/null || true
    fc-cache -fv
fi

# Install opencode (if not installed)
if ! command -v opencode &>/dev/null; then
    echo "Installing opencode..."
    curl -sS https://raw.githubusercontent.com/anomalyco/opencode/main/install.sh | sh
fi

# Stow dotfiles (exclude macOS-only dirs)
echo "Stowing dotfiles..."
cd "$HOME/dotfiles" || exit
stow -R -t ~ \
    nvim \
    starship \
    ghostty \
    wezterm \
    tmux \
    zsh \
    fastfetch \
    atuin \
    mpd \
    scripts \
    alacritty \
    herdr \
    rmpc \
    zed

echo "Dotfiles setup complete!"
echo ""
echo "⚠️  Post-install steps:"
echo "   1. Restart your terminal or run: source ~/.zshrc"
echo "   2. Open tmux and press 'prefix + I' (capital I) to install plugins"
echo "   3. Run :MasonInstallAll in neovim to install LSPs"
echo "   4. Log in to atuin: atuin login"
echo "   5. For WezTerm/Ghostty/Alacritty: choose one and set as default terminal"
echo "   6. To install Zed editor: visit https://zed.dev/download"
