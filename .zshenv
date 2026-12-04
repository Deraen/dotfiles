[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Ubuntu /etc/zsh/zshrc runs compinit before ~/.zshrc sets fpath; skip it
skip_global_compinit=1
