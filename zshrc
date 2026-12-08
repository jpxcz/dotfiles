# zmodload zsh/zprof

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

zstyle ':omz:update' mode disabled

typeset -U fpath
fpath=("$HOME/.zsh/completions" $fpath)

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

_nvm_load() {
    local nvm_path="$HOMEBREW_PREFIX/opt/nvm"

    if [[ ! -s "$nvm_path/nvm.sh" ]]; then
        nvm_path="$NVM_DIR"
    fi

    if [[ ! -s "$nvm_path/nvm.sh" ]]; then
        print -u2 "NVM installation not found"
        return 1
    fi

    unfunction nvm node npm npx yarn pnpm corepack

    source "$nvm_path/nvm.sh" || return 1

    if [[ -s "$nvm_path/etc/bash_completion.d/nvm" ]]; then
        source "$nvm_path/etc/bash_completion.d/nvm"
    elif [[ -s "$NVM_DIR/bash_completion" ]]; then
        source "$NVM_DIR/bash_completion"
    fi

    return 0
}

nvm()      { _nvm_load && nvm "$@"; }
node()     { _nvm_load && node "$@"; }
npm()      { _nvm_load && npm "$@"; }
npx()      { _nvm_load && npx "$@"; }
yarn()     { _nvm_load && yarn "$@"; }
pnpm()     { _nvm_load && pnpm "$@"; }
corepack() { _nvm_load && corepack "$@"; }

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
    compdef _kubectl k
fi

# =============================================================================
# Google Cloud SDK
# =============================================================================

GCLOUD_SDK="$HOME/Downloads/google-cloud-sdk"

[[ -f "$GCLOUD_SDK/path.zsh.inc" ]] &&
    source "$GCLOUD_SDK/path.zsh.inc"

_gcloud_lazy_completion() {
    local cmd="${words[1]}"

    source "$GCLOUD_SDK/completion.zsh.inc" || return 1

    local handler="${_comps[$cmd]}"

    if [[ -n "$handler" && "$handler" != "_gcloud_lazy_completion" ]]; then
        "$handler" "$@"
    fi
}

if [[ -f "$GCLOUD_SDK/completion.zsh.inc" ]]; then
    compdef _gcloud_lazy_completion gcloud gsutil bq
fi

# =============================================================================
# Applications
# =============================================================================

alias sqlterm="$HOME/code/sqlterm/sqlterm"

# =============================================================================
# Custom Commmands
# =============================================================================

if (( $+commands[fzf] )); then
    [[ -r "$HOME/.cache/zsh/fzf.zsh" ]] &&
        source "$HOME/.cache/zsh/fzf.zsh"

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

clear_terminal() {
    printf '\033[H\033[2J\033[3J'

    zle .reset-prompt
    zle .redisplay

    if [[ -n "$TMUX" ]]; then
        tmux clear-history -t "$TMUX_PANE"
    fi
}

zle -N clear_terminal
bindkey '^l' clear_terminal

# zprof
