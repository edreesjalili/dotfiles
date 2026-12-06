# Cozy Catppuccin Mocha macOS Zsh Profile

# 1. Homebrew PATH (Apple Silicon & Intel)
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# 2. Startup Banner (interactive terminal sessions only)
if [[ -t 1 ]] && command -v fastfetch >/dev/null 2>&1; then
  if [[ "${TERM_PROGRAM:-}" == "WezTerm" ]]; then
    _wez_logo="$HOME/.config/terminal-assets/fastfetch-lofi-wez.png"
    if [[ -f "$_wez_logo" ]]; then
      fastfetch --logo-type iterm --logo "$_wez_logo"
    else
      fastfetch --logo-type iterm
    fi
  else
    fastfetch
  fi
fi

# 3. Oh My Posh Prompt (Catppuccin Mocha easy-term)
if command -v oh-my-posh >/dev/null 2>&1; then
  _omp_theme="$HOME/.config/oh-my-posh/easy-term-mocha.omp.json"
  [[ -f "$_omp_theme" ]] || _omp_theme="easy-term"
  eval "$(oh-my-posh init zsh --config "$_omp_theme")"
fi

# 4. Zsh History, Prefix Search & Catppuccin Mocha Plugins
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS SHARE_HISTORY INC_APPEND_HISTORY HIST_REDUCE_BLANKS

bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
[[ -n "${terminfo[kcuu1]:-}" ]] && bindkey "${terminfo[kcuu1]}" history-beginning-search-backward
[[ -n "${terminfo[kcud1]:-}" ]] && bindkey "${terminfo[kcud1]}" history-beginning-search-forward

if [[ -n "${HOMEBREW_PREFIX:-}" ]]; then
  if [[ -f "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#585b70'
  fi
  if [[ -f "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  fi
fi

# 5. fzf + fd (Catppuccin Mocha, transparent bg for blur)
export FZF_DEFAULT_OPTS="--color=bg+:#313244,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc,marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 --height 40% --layout=reverse --border=rounded"
if command -v fd >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi
if [[ -t 1 ]] && command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

# 6. zoxide (smart cd; initialized after Oh My Posh)
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# 7. eza Helpers (modern ls with Nerd Font icons & git status)
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -la --icons --git --group-directories-first'
  alias lt='eza --tree --level=2 --icons --git'
fi

# 8. WezTerm Smooth Background Morph Trigger
bg-toggle() {
  if [[ "${TERM_PROGRAM:-}" == "WezTerm" ]]; then
    local stamp b64
    stamp="$(date +%s)000"
    b64="$(printf '%s' "$stamp" | base64 | tr -d '\n')"
    printf '\033]1337;SetUserVar=BG_TOGGLE=%s\007' "$b64"
    printf '\033[38;2;148;226;213mMorphing WezTerm background...\033[0m\n'
  else
    printf 'bg-toggle is for WezTerm sessions.\n' >&2
  fi
}

# 9. Yazi File Manager Wrapper (y — cd into last directory on exit)
if command -v yazi >/dev/null 2>&1; then
  y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp" || true
    if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
      builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
  }
fi

# 10. Spotify CLI Helper (sp — native macOS AppleScript, zero API key)
sp() {
  local action="${1:-status}"
  case "$action" in
    help|-h|--help)
      printf '\033[38;2;137;180;250mUsage:\033[0m sp [status|play|pause|toggle|next|prev|tui|help]\n'
      return 0
      ;;
    tui)
      if command -v spotify_player >/dev/null 2>&1; then
        spotify_player
      else
        printf 'spotify_player is not installed.\n' >&2
        return 1
      fi
      return 0
      ;;
    status|play|pause|toggle|next|prev) ;;
    *)
      printf 'Unknown action: %s (try: sp help)\n' "$action" >&2
      return 1
      ;;
  esac

  local running
  running="$(osascript -e 'tell application "System Events" to (name of processes) contains "Spotify"' 2>/dev/null || echo "false")"
  if [[ "$running" != "true" ]]; then
    printf '\033[38;2;108;112;134mSpotify is not running.\033[0m\n'
    return 0
  fi

  case "$action" in
    play)   osascript -e 'tell application "Spotify" to play' ;;
    pause)  osascript -e 'tell application "Spotify" to pause' ;;
    toggle) osascript -e 'tell application "Spotify" to playpause' ;;
    next)   osascript -e 'tell application "Spotify" to next track'; sleep 0.15 ;;
    prev)   osascript -e 'tell application "Spotify" to previous track'; sleep 0.15 ;;
  esac

  local info state title artist album icon
  info="$(osascript -e 'tell application "Spotify" to return (player state as string) & tab & name of current track & tab & artist of current track & tab & album of current track' 2>/dev/null || true)"
  if [[ -z "$info" ]]; then
    printf '\033[38;2;108;112;134mNo active Spotify track.\033[0m\n'
    return 0
  fi

  IFS=$'\t' read -r state title artist album <<< "$info"
  if [[ "$state" == "playing" ]]; then
    icon=$'\033[38;2;166;227;161m▶\033[0m'
  else
    icon=$'\033[38;2;250;179;135m⏸\033[0m'
  fi

  printf '%s \033[1;38;2;137;180;250m%s\033[0m' "$icon" "$title"
  [[ -n "$artist" ]] && printf ' \033[38;2;203;166;247m• %s\033[0m' "$artist"
  [[ -n "$album" ]] && printf ' \033[38;2;166;173;200m(%s)\033[0m' "$album"
  printf '\n'
}

# 11. Quality-of-Life Aliases
alias reload='source ~/.zshrc'
command -v lazygit >/dev/null 2>&1 && alias lg='lazygit'
