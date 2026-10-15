# Managed by rice-setup. Sourced from ~/.zshrc.  (type `keys` for the cheat sheet)

# ---------- history ----------
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS AUTO_CD INTERACTIVE_COMMENTS NO_BEEP

# ---------- completion ----------
autoload -Uz compinit && compinit -C
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ---------- keys ----------
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^ ' autosuggest-accept        # Ctrl+Space accepts the grey suggestion

# ---------- tools ----------
export PATH="$HOME/.local/bin:$PATH"
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
command -v fzf      >/dev/null && source <(fzf --zsh 2>/dev/null)
export EDITOR="code --wait"
export BAT_THEME="ansi"

# fzf: Ctrl+T pick a file (with preview), Alt+C jump to a folder (with tree), Ctrl+R history
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude node_modules'
export FZF_DEFAULT_OPTS='--height 45% --layout=reverse --border=rounded --info=inline --color=bg+:#163044,fg:#d3dfe7,hl:#66a8dc,fg+:#d3dfe7,hl+:#70c6d8,pointer:#e6caa4,prompt:#66a8dc,info:#5d84a0,border:#234a63,marker:#88c4a6'
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons --color=always {}'"

# ---------- ls / cat ----------
if command -v eza >/dev/null; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -l --icons --git -a --group-directories-first --time-style=relative'
  alias lt='eza --tree --level=2 --icons --group-directories-first'
fi
command -v bat >/dev/null && alias cat='bat --paging=never'
alias ..='cd ..'
alias ...='cd ../..'
alias c='clear'

# ---------- git ----------
alias g='git'
alias gs='git status -sb'
alias gd='git diff'
alias gds='git diff --staged'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gpl='git pull'
alias gl='git log --oneline --graph --decorate -20'
alias gco='git checkout'
alias gcb='git checkout -b'
alias lg='lazygit'

# ---------- node / python ----------
alias ni='npm install'
alias nr='npm run'
alias nd='npm run dev'
alias nb='npm run build'
alias pn='pnpm'
mkvenv() { # create + activate a venv (uses uv when present)
  local d="${1:-.venv}"
  if command -v uv >/dev/null; then uv venv "$d"; else python3 -m venv "$d"; fi
  source "$d/bin/activate"
}
alias va='source .venv/bin/activate'
alias ml='source ~/.venvs/ml/bin/activate'     # the ML env (torch, numpy, pandas, opencv, jupyter)
alias jl='jupyter lab'

# ---------- everyday helpers ----------
# oh-my-zsh and friends define aliases with some of these names; a function can't replace an alias without this.
for _n in mkcd serve killport gcl p pc extract cheat wx mkvenv; do unalias "$_n" 2>/dev/null; done; unset _n
mkcd()  { mkdir -p -- "$1" && cd -- "$1"; }
serve() { python3 -m http.server "${1:-8000}"; }                       # serve this folder
killport() { local p; p=$(ss -ltnp "sport = :$1" 2>/dev/null | grep -o 'pid=[0-9]*' | head -1 | cut -d= -f2); [ -n "$p" ] && kill -9 "$p" && echo "killed $p" || echo "nothing on :$1"; }
gcl()   { git clone "$1" && cd "$(basename "$1" .git)"; }                # clone and enter
p()     { local d; d=$(fd -t d -d 2 . ~/Projects 2>/dev/null | fzf --prompt='project > ') && cd "$d"; }   # fuzzy-jump to a project
pc()    { p && code .; }                                                 # ...and open it in VS Code
extract() { case "$1" in *.tar.gz|*.tgz) tar xzf "$1";; *.tar.xz) tar xJf "$1";; *.tar.bz2) tar xjf "$1";; *.tar) tar xf "$1";; *.zip) unzip "$1";; *.gz) gunzip "$1";; *) echo "unknown archive: $1";; esac; }
cheat() { curl -s "cheat.sh/$1"; }
wx()    { curl -s "wttr.in/${1:-Kathmandu}?0"; }
alias clip='wl-copy'
alias paste='wl-paste'
alias ports='ss -tulpn'
alias update='sudo dnf upgrade --refresh -y'
alias reload='exec zsh'

# ---------- kitty extras ----------
if [ "$TERM" = "xterm-kitty" ]; then
  alias ssh='kitten ssh'      # keeps kitty features on remote machines
  alias icat='kitten icat'    # show an image in the terminal
  alias d='kitten diff'       # side-by-side diff with syntax colours
fi

# ---------- eye candy ----------
alias ff='fastfetch'
alias viz='cava'
alias matrix='cmatrix -ab -C cyan'
alias bonsai='cbonsai -li'
alias top='btop'

# ---------- plugins (must be last) ----------
[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#5d84a0'
alias keys='bat --paging=never -l md ~/.local/share/rice-setup/cheatsheet.md 2>/dev/null || cat ~/.local/share/rice-setup/cheatsheet.md'
