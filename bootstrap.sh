mkdir -p "$HOME/.zsh/completions"
kubectl completion zsh > "$HOME/.zsh/completions/_kubectl"

mkdir -p "$HOME/.cache/zsh"
fzf --zsh > "$HOME/.cache/zsh/fzf.zsh"
