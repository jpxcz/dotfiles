# =============================================================================
# Environment
# =============================================================================

export EDITOR="vim"
export VISUAL="$EDITOR"

export HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"
export ANDROID_HOME="$HOME/Library/Android/sdk"
export GOPATH="$HOME/go"
export NVM_DIR="$HOME/.nvm"

# =============================================================================
# PATH
# =============================================================================

# Automatically remove duplicate PATH entries
typeset -U path PATH

path=(
    "$HOMEBREW_PREFIX/opt/llvm/bin"
    "$HOMEBREW_PREFIX/opt/mysql@8.0/bin"
    "$HOME/.local/bin"
    "$HOME/.yarn/bin"
    "$HOME/.config/yarn/global/node_modules/.bin"
    $path
    "$HOME/bin"
    "$GOPATH/bin"
    "$HOME/.pub-cache/bin"
    "$ANDROID_HOME/emulator"
    "$ANDROID_HOME/tools"
    "$ANDROID_HOME/tools/bin"
    "$ANDROID_HOME/platform-tools"
)

export PATH

# =============================================================================
# Oh My Zsh
# =============================================================================

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="jp"
plugins=(git)

source "$ZSH/oh-my-zsh.sh"

# =============================================================================
# History
# =============================================================================

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_SAVE_NO_DUPS

# =============================================================================
# Node.js / NVM
# =============================================================================

if [[ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ]]; then
    source "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
elif [[ -s "$NVM_DIR/nvm.sh" ]]; then
    source "$NVM_DIR/nvm.sh"
fi

if [[ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ]]; then
    source "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"
elif [[ -s "$NVM_DIR/bash_completion" ]]; then
    source "$NVM_DIR/bash_completion"
fi

# =============================================================================
# Docker
# =============================================================================

alias dkn='docker inspect -f "{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}"'
alias dkl='docker logs -f -n 10'

alias dkc='docker-compose -f docker-compose.yaml up -d'
alias dkcd='docker-compose -f docker-compose.dev.yaml up -d'
alias dkcm='docker-compose -f docker-compose.mac.yaml up -d'
alias dkcmb='docker-compose -f docker-compose.mac.yaml build --build-arg NPM_TOKEN'

alias dkprune='/opt/docker_prune.sh'

# Stop all running containers
dks() {
    local containers
    containers=$(docker ps -q) || return

    [[ -n "$containers" ]] || return 0

    docker stop ${(f)containers}
}

# =============================================================================
# Kubernetes
# =============================================================================

if (( $+commands[kubectl] )); then
    alias k='kubectl'

    source <(kubectl completion zsh)
    compdef _kubectl k
fi

# =============================================================================
# Google Cloud SDK
# =============================================================================

GCLOUD_SDK="$HOME/Downloads/google-cloud-sdk"

[[ -f "$GCLOUD_SDK/path.zsh.inc" ]] &&
    source "$GCLOUD_SDK/path.zsh.inc"

[[ -f "$GCLOUD_SDK/completion.zsh.inc" ]] &&
    source "$GCLOUD_SDK/completion.zsh.inc"

# =============================================================================
# Applications
# =============================================================================

alias sqlterm="$HOME/code/sqlterm/sqlterm"

# =============================================================================
# FZF
# =============================================================================

if (( $+commands[fzf] )); then
    source <(fzf --zsh)

    work_directory() {
        local dir
        local directories=(
            "$HOME/edgewater"
            "$HOME/code"
            "$HOME/TableSwift/code"
            "$HOME/work"
        )

        dir=$(
            find "${directories[@]}" \
                -mindepth 1 \
                -maxdepth 2 \
                -type d 2>/dev/null |
            fzf --height 40% --reverse
        )

        [[ -n "$dir" ]] && cd -- "$dir"

        zle reset-prompt
    }

    zle -N work_directory
    bindkey '^f' work_directory
fi
