# ====================== Environment & PATH ======================
typeset -U PATH
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"
export PATH="/opt/nvim-linux-x86_64/bin:$PATH"

# ====================== History ======================
HISTFILE=$HOME/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt AUTO_CD
setopt AUTO_MENU
setopt COMPLETE_IN_WORD
setopt INTERACTIVE_COMMENTS
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS

# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
export TMUX_CONF="$HOME/.config/tmux/tmux.conf" # tmux
export TEALDEER_CONFIG_DIR="$HOME/.config/tealdeer/" # tldr
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml" # starship
export MANPATH="/usr/local/man:$MANPATH"

# ====================== Completions ======================
fpath=(~/zsh/completions $fpath)

# ====================== Oh My Zsh ======================
# path on mac : ~/.oh-my-zsh/custom/plugins/
# then run git clone <link in the to plugin repo>
plugins=(
    git 
    ## with oh-my-zsh (not homebrew)
    zsh-syntax-highlighting
    zsh-autosuggestions
    # zsh-system-clipboard
)

source $ZSH/oh-my-zsh.sh
# bindkey -r '^['

# ====================== Extra Completions ======================
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# atuin
export PATH="$HOME/.atuin/bin:$PATH"

# fnm
FNM_PATH="$HOME/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell zsh)"
fi

# ====================== Custom Configs ======================
# If Using ZVM: some shell keybinds may need to be added to zsh_after_init_commands()
[ -f ~/zsh/zvm-config.zsh ] && source ~/zsh/zvm-config.zsh 
# must have zsh-vi-mode installed
source "$HOME/.oh-my-zsh/custom/plugins/zsh-vi-mode/zsh-vi-mode.plugin.zsh"

#============ Default zsh vi mode ===========
# set -o vi 

#============ Editors ===========
export EDITOR=nvim
export VISUAL=nvim

# ctrl y accept requires zsh-autosuggestions to be active
# bindkey -M viins '^Y' autosuggest-accept 

# bindkey -M viins '^P' up-line-or-beginning-search
# bindkey -M viins '^N' down-line-or-beginning-search

# ====================== FZF conf ======================
# Set up FZF key bindings and fuzzy completion
# Keymaps for this is available at https://github.com/junegunn/fzf-git.sh
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git "
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

export FZF_DEFAULT_OPTS="--height 50% --layout=default --border --color=hl:#2dd4bf"

# Setup fzf previews
export FZF_CTRL_T_OPTS="--preview 'bat --color=always -n --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --icons=always --tree --color=always {} | head -200'"

# fzf preview for tmux
export FZF_TMUX_OPTS=" -p90%,70% "  

# ================ Initializers and Sources ==============
eval "$(dircolors)"

# wtp (gitworktree plus)
command -v wtp &>/dev/null && eval "$(wtp shell-init zsh)"

# gitbutler
command -v but &>/dev/null && eval "$(but completions zsh)"

# starship 
eval "$(starship init zsh)"

eval "$(zoxide init zsh)" # zoxide

eval "$(fzf --zsh)" # fzf
source ~/scripts/fzf-git.sh # fzf git

# Atuin configs
command -v atuin &>/dev/null && eval "$(atuin init zsh)"
bindkey '^r' atuin-search-viins
bindkey -M vicmd '^r' atuin-search-vicmd
bindkey '^[[A' atuin-up-search-viins
bindkey '^[OA' atuin-up-search-viins
bindkey -M vicmd '^[[A' atuin-up-search-vicmd
bindkey -M vicmd '^[OA' atuin-up-search-vicmd

# ============= Sesh Tmux conf ==============
function sesh-sessions() {
    {
        exec </dev/tty
        exec <&1
        local session
        session=$(
            sesh list -t -c | fzf --height 50% --border-label ' sesh ' --border --prompt '🛸  '
        )
        zle reset-prompt > /dev/null 2>&1 || true
        [[ -z "$session" ]] && return
        sesh connect $session
    }
}

zle     -N             sesh-sessions
bindkey -M emacs '\es' sesh-sessions
bindkey -M vicmd '\es' sesh-sessions
bindkey -M viins '\es' sesh-sessions

# ================= ALIAS ===================
# For Running Go Server using Air
alias air='$(go env GOPATH)/bin/air'

# other Aliases shortcuts
alias c="clear"
alias e="exit"
alias vim="nvim"
alias cat='bat'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Tmux 
alias tmux="tmux -f $TMUX_CONF"
alias a="attach"
# calls the tmux new session script
alias tns="~/scripts/tmux-sessionizer.sh"

# fzf 
# called from ~/scripts/
alias nlof="~/scripts/fzf_listoldfiles.sh"
# opens documentation through fzf (eg: git,zsh etc.)
alias fman="compgen -c | fzf | xargs man"

# zoxide (called from ~/scripts/)
alias nzo="~/scripts/zoxide_openfiles_nvim.sh"

# Next level ls (options:  --no-filesize --no-time --no-permissions)
alias ls="eza --no-filesize --long --color=always --icons=always --no-user"
alias ll='eza -lah --icons --group-directories-first'
alias la='eza -a --icons'

# tree
alias tree="tree -L 3 -a -I '.git' --charset X "
alias dtree="tree -L 3 -a -d -I '.git' --charset X "

# lstr
alias lstr="lstr --icons"

# git aliases
alias gt="git"
alias ga="git add ."
alias gaa="git add ."
alias gs="git status -s"
alias gc='git commit -m'
alias gcm='git commit -m'
alias gp='git push'
alias gl='git pull'
alias gd='git diff'
alias gb='git branch'
alias gco='git checkout'
alias glog='git log --oneline --graph --all'
alias gh-create='gh repo create --private --source=. --remote=origin && git push -u --all && gh browse'

alias nvim-scratch="NVIM_APPNAME=nvim-scratch nvim"
alias nvimn="NVIM_APPNAME=nvim-nightly $HOME/.local/nvim-nightly/bin/nvim"
alias nvimmin="NVIM_APPNAME=nvim-min nvim"
alias nvimpack="NVIM_APPNAME=nvim-pack nvim"

# lazygit
alias lg="lazygit"

# mpd start alias
alias mpds="mpd ~/.config/mpd/mpd.conf"

# obsidian vault path (update this to your actual vault location)
# alias sethvault="cd ~/Documents/obsidian/sethVault/"

# docker
alias d='docker'
alias dc='docker compose'
alias dps='docker ps'
alias dex='docker exec -it'

# kubernetes
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgd='kubectl get deploy'

# maven
alias mvnc='mvn clean'
alias mvni='mvn clean install'
alias mvnt='mvn test'

# rsync
alias rsynct="rsync -avh --progress --partial"

# brew installations (new mac systems brew path: opt/homebrew , not usr/local )
# source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
# source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# (fnm is initialized above in the PATH section)
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH


# Added by Antigravity CLI installer
export PATH="/home/bhumitbedse/.local/bin:$PATH"

# window title: icon + path
_set_title() { printf '\033]2;%s\007' "${PWD/#$HOME/~}"; }
autoload -Uz add-zsh-hook
add-zsh-hook precmd _set_title
