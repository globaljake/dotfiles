export PATH=$HOME/bin:/usr/local/bin:/usr/local/sbin:/opt/homebrew/bin:$PATH
export EDITOR="nvim"

# mise (runtime version manager)
eval "$(mise activate zsh)"

# zoxide (smarter cd)
eval "$(zoxide init zsh)"

# fzf (fuzzy finder)
source <(fzf --zsh)

# zsh plugins
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source $(brew --prefix)/share/zsh-history-substring-search/zsh-history-substring-search.zsh
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# history substring search keybindings
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# git aliases (standard oh-my-zsh aliases, no framework)
autoload -Uz compinit && compinit
source ~/.dotfiles/.config/git.zsh

# starship prompt
eval "$(starship init zsh)"

# Ghostty shell integration (manual). Ghostty only auto-injects this into the
# first shell it launches, so tmux's inner shells miss it. Sourcing it here
# emits OSC 133 prompt marks inside tmux panes, which powers cursor-click-to-move.
if [[ -n "$GHOSTTY_RESOURCES_DIR" ]]; then
  builtin source "$GHOSTTY_RESOURCES_DIR"/shell-integration/zsh/ghostty-integration
fi

# # auto-launch tmux
# if command -v tmux &> /dev/null && [ -n "$PS1" ] && [[ ! "$TERM" =~ screen ]] && [[ ! "$TERM" =~ tmux ]] && [ -z "$TMUX" ]; then
#   exec tmux
# fi

# aliases
alias gas="git add . && git status"
alias ls="eza"
alias ll="eza -l"
alias la="eza -la"
alias tree="eza --tree"
alias cat="bat"
alias flush="killall claude 2>/dev/null; killall node 2>/dev/null; sudo purge"

# tshare — share a ttyd terminal over a public Cloudflare quick tunnel.
# Forwards all args to ttyd; auto-detects -p/--port to point the tunnel.
# View-only by default (ttyd default). Pass -W to make it writable.
#
# Examples:
#   tshare tmux attach -t work          # share existing tmux, read-only
#   tshare -W tmux attach -t work       # writable
#   tshare -p 8080 bash                 # custom port + share a bash shell
#   tshare -t fontSize=16 tmux attach -t work   # any ttyd flag passes through
tshare() {
  local port=7681
  local args=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -p|--port)
        port="$2"
        args+=("$1" "$2")
        shift 2
        ;;
      *)
        args+=("$1")
        shift
        ;;
    esac
  done

  ttyd "${args[@]}" >/tmp/ttyd.log 2>&1 &
  local ttyd_pid=$!
  trap "kill $ttyd_pid 2>/dev/null; rm -f /tmp/ttyd.log" EXIT INT TERM
  cloudflared tunnel --url "http://localhost:$port"
}
export PATH="$HOME/.local/bin:$PATH"

[ -f "/Users/globaljake/.ghcup/env" ] && . "/Users/globaljake/.ghcup/env" # ghcup-env
