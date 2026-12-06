#!/usr/bin/env bash
set -euo pipefail

INSTALL_PACKAGES=false
for arg in "$@"; do
  case "$arg" in
    --install-packages) INSTALL_PACKAGES=true ;;
    -h|--help)
      echo "Usage: ./install-macos.sh [--install-packages]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

copy_with_backup() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" ]]; then
    cp -f "$dst" "${dst}.bak"
  fi
  cp -f "$src" "$dst"
}

if [[ "$INSTALL_PACKAGES" == true ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew is required for --install-packages. Install it first:" >&2
    echo '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"' >&2
    exit 1
  fi

  echo "Installing CLI tools, TUIs, and shell plugins via Homebrew..."
  brew install \
    oh-my-posh \
    fastfetch \
    fzf \
    zoxide \
    bat \
    eza \
    lazygit \
    git-delta \
    yazi \
    btop \
    ripgrep \
    fd \
    spicetify-cli \
    spotify_player \
    zsh-autosuggestions \
    zsh-syntax-highlighting

  echo "Installing WezTerm and JetBrainsMono Nerd Font..."
  brew install --cask wezterm font-jetbrains-mono-nerd-font
fi

echo "Restoring macOS configs and assets..."

# 1. Terminal assets (PNGs, animated GIFs)
mkdir -p "$HOME/.config/terminal-assets"
cp -f "$REPO_ROOT"/assets/* "$HOME/.config/terminal-assets/"

# 2. WezTerm
copy_with_backup "$REPO_ROOT/wezterm/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua"

# 3. Oh My Posh theme
copy_with_backup "$REPO_ROOT/oh-my-posh/easy-term-mocha.omp.json" "$HOME/.config/oh-my-posh/easy-term-mocha.omp.json"

# 4. Fastfetch config (expand home directory token)
ff_dest="$HOME/.config/fastfetch/config.jsonc"
mkdir -p "$(dirname "$ff_dest")"
[[ -e "$ff_dest" ]] && cp -f "$ff_dest" "${ff_dest}.bak"
sed "s|{{USERPROFILE_FWD}}|$HOME|g" "$REPO_ROOT/fastfetch/config.jsonc" > "$ff_dest"

# 5. Zsh profile
copy_with_backup "$REPO_ROOT/zsh/.zshrc" "$HOME/.zshrc"

# 6. bat config & Catppuccin Mocha theme
bat_dir="$(bat --config-dir 2>/dev/null || echo "$HOME/.config/bat")"
copy_with_backup "$REPO_ROOT/bat/config" "$bat_dir/config"
copy_with_backup "$REPO_ROOT/bat/themes/Catppuccin Mocha.tmTheme" "$bat_dir/themes/Catppuccin Mocha.tmTheme"
tr -d '\r' < "$bat_dir/config" > "${bat_dir}/config.tmp" && mv "${bat_dir}/config.tmp" "$bat_dir/config"
command -v bat >/dev/null 2>&1 && bat cache --build

# 7. Delta + Git integration
delta_dest="$HOME/.config/delta/catppuccin.gitconfig"
copy_with_backup "$REPO_ROOT/delta/catppuccin.gitconfig" "$delta_dest"
if command -v git >/dev/null 2>&1; then
  git config --global include.path "$delta_dest"
  git config --global core.pager delta
  git config --global interactive.diffFilter "delta --color-only"
  git config --global delta.navigate true
  git config --global delta.side-by-side true
  git config --global delta.line-numbers true
  git config --global delta.features catppuccin-mocha
  git config --global merge.conflictstyle diff3
fi

# 8. Lazygit
lg_dir="$(lazygit --print-config-dir 2>/dev/null || echo "$HOME/Library/Application Support/lazygit")"
copy_with_backup "$REPO_ROOT/lazygit/config.yml" "$lg_dir/config.yml"

# 9. Yazi theme
copy_with_backup "$REPO_ROOT/yazi/theme.toml" "$HOME/.config/yazi/theme.toml"

# 10. btop (Catppuccin Mocha with transparent background)
copy_with_backup "$REPO_ROOT/btop/btop.conf" "$HOME/.config/btop/btop.conf"
copy_with_backup "$REPO_ROOT/btop/themes/catppuccin_mocha.theme" "$HOME/.config/btop/themes/catppuccin_mocha.theme"
tr -d '\r' < "$HOME/.config/btop/btop.conf" > "$HOME/.config/btop/btop.conf.tmp" && mv "$HOME/.config/btop/btop.conf.tmp" "$HOME/.config/btop/btop.conf"

# 11. spotify_player
copy_with_backup "$REPO_ROOT/spotify-player/app.toml" "$HOME/.config/spotify-player/app.toml"
copy_with_backup "$REPO_ROOT/spotify-player/theme.toml" "$HOME/.config/spotify-player/theme.toml"

echo ""
echo "macOS dotfiles restored cleanly! Open WezTerm (or run 'source ~/.zshrc')."
echo "Optional (Spicetify Catppuccin Mocha for /Applications/Spotify.app):"
echo "  spicetify && curl -fsSL https://github.com/catppuccin/spicetify/archive/refs/heads/main.zip -o /tmp/ctp-spicetify.zip && unzip -q /tmp/ctp-spicetify.zip -d /tmp/ctp-sp && mkdir -p ~/.config/spicetify/Themes && cp -R /tmp/ctp-sp/spicetify-main/catppuccin ~/.config/spicetify/Themes/ && spicetify config current_theme catppuccin color_scheme mocha inject_css 1 inject_theme_js 1 replace_colors 1 overwrite_assets 1 && spicetify backup apply"
