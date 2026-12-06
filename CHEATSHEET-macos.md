# Cozy Catppuccin Mocha macOS Workstation — Reference & Tips

Quick-reference guide for every terminal, Zsh helper, TUI, and Spotify tool configured by `install-macos.sh`.

> Tip: View this anytime right in your terminal with `bat ~/dotfiles/CHEATSHEET-macos.md`.

---

## 1. Top Daily Combos

| Goal | Fast Workflow |
| :--- | :--- |
| Jump to a project | `z <partial-name>` (`zoxide`) or `zi` for interactive fuzzy jump |
| Pick a file into your command | `Ctrl+T` (`fzf` powered by `fd`) |
| `cd` into a fuzzy folder | `Alt+C` (`fzf` directory jump — enable "Use Option as Meta" if needed) |
| Re-run an old command | Start typing and press `→` (`zsh-autosuggestions`) or press `Ctrl+R` |
| Browse folders & land in one | `y` (`yazi` wrapper) → navigate → `q` (`cd`s on exit) |
| Search code fast | `rg "pattern"` (automatically respects `.gitignore`) |
| Stage, diff, commit & push | `lg` (`lazygit` + `delta` side-by-side diffs) |
| Control Spotify without leaving terminal | `sp`, `sp toggle`, `sp next`, or `sp tui` (`spotify_player`) |
| Inspect CPU, RAM, GPU, & processes | `btop` |

---

## 2. WezTerm (`~/.config/wezterm/wezterm.lua`)

Uses **Catppuccin Mocha**, **`JetBrainsMono Nerd Font`** (`13pt`), native macOS window blur (`macos_window_background_blur = 25`), `MacOsNative` integrated traffic-light title bar, and animated rainy-window backgrounds (`~/.config/terminal-assets/`).

- **Smooth 10-minute background morph:** Automatically cross-fades between lofi (`cozy-mocha-bg.gif`) and impasto (`cozy-mocha-impasto.gif`) every 10 minutes.
- `Cmd+Shift+B` or `bg-toggle` — Trigger an instant 4-second smooth morph between lofi and impasto.
- `Cmd+T` — New tab
- `Cmd+Shift+D` / `Cmd+Shift+-` — Split pane horizontally / vertically
- `Cmd+W` — Close current pane
- `Cmd+Ctrl+F` — Toggle native macOS fullscreen

---

## 3. Zsh & Shell Helpers (`~/.zshrc`)

Configured with **Oh My Posh** (`~/.config/oh-my-posh/easy-term-mocha.omp.json`), **Fastfetch** (`~/.config/fastfetch/config.jsonc`), `zsh-autosuggestions`, and `zsh-syntax-highlighting`.

### History, Completions & `fzf`
- `→` — Accept inline grey autosuggestion from history (`#585b70`)
- `Up` / `Down` — Prefix-filtered history search (type `git ` then press `↑` to cycle only `git` commands)
- `Ctrl+R` — Fuzzy command history search (`fzf`)
- `Ctrl+T` — Fuzzy file picker (`fzf` backed by `fd`, ignoring `.git`)

### Modern Replacements & Helpers
- **`eza` (`ls`, `ll`, `lt`):**
  - `ls` — Clean icon listing, directories first
  - `ll` — Detailed table with permissions, sizes, and Git status column
  - `lt` — 2-level Git-aware tree view (pass `-L 3` for deeper trees, e.g. `lt -L 3`)
- **`zoxide` (`z`, `zi`):** Learns directories you visit. Use `z dot` instead of `cd ~/dotfiles`, or `zi` to pick with `fzf`.
- **`bat`:** Syntax-highlighted `cat` replacement themed in Catppuccin Mocha (`~/.config/bat/config`).
  - Tip: Colorize `--help` output cleanly with `rg --help | bat -plhelp`.
- **`reload`:** Re-source `~/.zshrc` cleanly after edits.

---

## 4. Search & File Navigation — `rg`, `fd`, `yazi`

### `ripgrep` (`rg`) — Content Search
Skips `.git/` and `.gitignore`d directories (`node_modules`, `target`, `dist`) automatically.
- `rg "TODO"` — Search recursively in current directory
- `rg -i "timeout"` — Case-insensitive search
- `rg -S "Error"` — Smart-case (case-insensitive unless uppercase is present)
- `rg -t py "def "` / `rg -g "*.yaml" "widgets"` — Filter by file type or glob
- `rg -l "pattern"` — Print matching file paths only
- `rg -C 2 "pattern"` — Show 2 lines of context above and below each match

### `fd` — File Finder
- `fd config` — Find files/folders matching `config`
- `fd -e lua` — Find all `.lua` files
- `fd -t d` — Directories only (`-t f` for files only)
- `fd -H` — Include hidden/dotfiles (`-I` to ignore `.gitignore`)

### `yazi` (`y`) — Terminal File Manager
Configured in `~/.config/yazi/theme.toml`. Always launch with **`y`** (instead of `yazi`) so quitting drops your shell into the folder you ended up in.
- `j` / `k` or `↑` / `↓` — Move up/down
- `h` / `l` or `←` / `→` — Parent directory / enter directory (or preview/open file)
- `Enter` — Open selected file (`Cmd+Click` or `o` in macOS QuickLook/open)
- `Space` — Select/deselect items (for batch copy/move/delete)
- `y` / `x` / `p` — Yank (copy) / cut / paste
- `a` — Create file (or folder if ending with `/`)
- `r` — Rename
- `d` — Move to macOS Trash (`D` for permanent delete)
- `/` — Filter current directory (`f` or `s` for search)
- `z` — Jump to a `zoxide` directory inside Yazi
- `q` — Quit **and `cd`** into current Yazi directory (`Q` quits without changing directory)

---

## 5. Git Workflow — `lazygit` (`lg`) & `delta`

### `delta` (`~/.config/delta/catppuccin.gitconfig`, `~/.gitconfig`)
Wired automatically as `core.pager = delta` with `side-by-side = true` and `line-numbers = true`.
- Run `git diff`, `git show <sha>`, or `git log -p` as normal.
- Press `n` / `N` inside the pager to jump to the next/previous file (`navigate = true`).
- If copying from terminal without line numbers/side-by-side, pass `git --no-pager diff`.

### `lazygit` (`lg`, `~/Library/Application Support/lazygit/config.yml`)
- **Panels:** `1` Status · `2` Files · `3` Branches · `4` Commits · `5` Stash (or `Tab` / `h` / `l`)
- **Files panel:**
  - `Space` — Stage/unstage file
  - `a` — Stage/unstage all files
  - `Enter` — Drill into hunks/lines; press `Space` to stage individual lines or `v` for range selection
  - `d` — Discard changes (with confirmation)
- **Committing & Syncing:**
  - `c` — Commit (type message → `Enter`)
  - `A` — Amend last commit
  - `P` / `p` — Push / Pull
  - `b` — Switch/checkout branch (`n` to create new branch)
  - `s` — Stash changes
  - `z` — Undo last Git action (uses Git reflog safely)
  - `?` — Full keybinding menu · `q` — Quit

---

## 6. System Monitoring — `btop`

Configured at `~/.config/btop/btop.conf` and `~/.config/btop/themes/catppuccin_mocha.theme` with `theme_background = False` so WezTerm’s macOS blur shows through.
- **Launch:** `btop`
- `j` / `k` — Scroll process list (`vim_keys = True`)
- `f` — Filter processes by name (`Esc` or `c` to clear)
- `t` — Toggle process tree view (`e` expand/collapse)
- `s` / `r` — Change sort column / reverse sort order
- `K` — Kill selected process (prompts confirmation)
- `1` / `2` / `3` / `4` — Show/hide CPU, Memory, Network, Processes boxes
- `p` — Cycle layout presets
- `Esc` or `m` — Open in-app options menu · `q` — Quit

---

## 7. Spotify Suite — `sp`, `spotify_player`, & Spicetify

### `sp` Zsh CLI Helper (via macOS AppleScript)
Controls the macOS Spotify app natively with zero API key:
- `sp` / `sp status` — Print current track, artist, album, and play/pause state
- `sp toggle` / `sp play` / `sp pause` — Playback control
- `sp next` / `sp prev` — Skip forward / backward
- `sp tui` — Launch `spotify_player`
*(Note: macOS will ask once for Automation permission to let Terminal/WezTerm control Spotify.)*

### `spotify_player` (`sp tui`, `~/.config/spotify-player/`)
- `Space` — Play / Pause
- `n` / `p` — Next / Previous track
- `+` / `-` / `_` — Volume up / down / mute
- `/` — Search Spotify (tracks, albums, artists, playlists)
- `D` — **Switch Spotify Connect device** (control Spotify Desktop or phone remotely)
- `u p` / `u a` / `u A` — Browse your playlists / followed artists / saved albums
- `g c` / `g  ` — Jump to current track / currently playing context
- `R` — Refresh/restart playback state · `?` — All keybindings · `q` — Quit

### Spicetify (`~/.config/spicetify/config-xpui.ini`)
Applies **Catppuccin Mocha** to `/Applications/Spotify.app`:
- **Change accent color:** Open Spotify **Settings** → pick any Catppuccin accent.
- **After Spotify auto-updates:** Run:
  ```zsh
  spicetify backup apply
  ```
- **Revert Spotify back to stock:** `spicetify restore`

---

## 8. Maintenance & Dotfiles Sync

- **Update all Homebrew tools & fonts:**
  ```zsh
  brew update && brew upgrade
  ```
- **Pull & restore dotfiles on a fresh Mac:**
  ```zsh
  chmod +x install-macos.sh
  ./install-macos.sh --install-packages
  ```
  *(Re-applying config changes only without Homebrew installs: `./install-macos.sh`)*
