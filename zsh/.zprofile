export LANG=en_US.UTF-8

# ============== All PATHS ============

# Add local ~/scripts to the PATH
export PATH="$HOME/scripts:$PATH"
# Mason
export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"

# Console Ninja
export PATH=~/.console-ninja/.bin:$PATH

# bun
# bun completions
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# ripgrep
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgreprc"

# ============== Langs ================

# Golang
export GOPATH=$HOME/go
export PATH=$GOPATH/bin:$PATH

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"


# Added by Antigravity CLI installer
export PATH="/home/bhumitbedse/.local/bin:$PATH"
