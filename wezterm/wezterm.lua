local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Shell & Startup
config.default_prog = { 'pwsh.exe', '-NoLogo' }
config.default_cwd = wezterm.home_dir
config.max_fps = 60

-- Typography & Palette
config.color_scheme = 'Catppuccin Mocha'
config.font = wezterm.font('JetBrainsMono NF')
config.font_size = 10.0
config.line_height = 1.0
config.default_cursor_style = 'SteadyBar'

-- Frosted Acrylic Title Bar + Windows 11 Backdrop
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
config.integrated_title_button_style = 'Windows'
config.initial_cols = 130
config.initial_rows = 30
config.window_background_opacity = 0.75
config.win32_system_backdrop = 'Acrylic'
config.window_padding = {
  left = 20,
  right = 20,
  top = 14,
  bottom = 18,
}

-- Layered Cozy Background (Catppuccin Mocha glass base underneath lofi GIF, matching Windows Terminal)
config.background = {
  {
    source = { Color = '#1e1e2e' },
    width = '100%',
    height = '100%',
    opacity = 0.72,
  },
  {
    source = { File = wezterm.home_dir .. '/.config/terminal-assets/cozy-mocha-impasto.gif' },
    width = 'Cover',
    height = 'Cover',
    opacity = 0.62,
    hsb = { brightness = 1.25, saturation = 1.12, hue = 1.0 },
    repeat_x = 'NoRepeat',
    repeat_y = 'NoRepeat',
    horizontal_align = 'Center',
    vertical_align = 'Middle',
  },
}

-- Frosted Dark Translucent Title/Tab Bar (matches Windows Terminal)
config.use_fancy_tab_bar = true
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = false
config.show_new_tab_button_in_tab_bar = true
config.tab_max_width = 28

config.window_frame = {
  font = wezterm.font({ family = 'Segoe UI', weight = 'DemiBold' }),
  font_size = 9.5,
  active_titlebar_bg = 'none',
  inactive_titlebar_bg = 'none',
}

config.colors = {
  tab_bar = {
    active_tab = {
      bg_color = 'rgba(30, 30, 46, 0.85)',
      fg_color = '#cdd6f4',
    },
    inactive_tab = {
      bg_color = 'rgba(24, 24, 37, 0.35)',
      fg_color = '#a6adc8',
    },
    inactive_tab_hover = {
      bg_color = 'rgba(49, 50, 68, 0.70)',
      fg_color = '#cdd6f4',
    },
    new_tab = {
      bg_color = 'none',
      fg_color = '#a6adc8',
    },
    new_tab_hover = {
      bg_color = 'rgba(49, 50, 68, 0.70)',
      fg_color = '#cdd6f4',
    },
  },
}

wezterm.on('format-tab-title', function(tab, tabs, panes, cfg, hover, max_width)
  local title = tab.active_pane.title
  local base = title:match('[^\\/]+$') or title
  if base:lower() == 'pwsh.exe' or base:lower() == 'powershell.exe' then
    title = ' PowerShell'
  end
  return ' ' .. title .. ' '
end)

-- Practical Keybindings for Borderless Usage
config.keys = {
  { key = 'd', mods = 'ALT|SHIFT', action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '-', mods = 'ALT|SHIFT', action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'w', mods = 'CTRL|SHIFT', action = wezterm.action.CloseCurrentPane { confirm = false } },
  { key = 't', mods = 'CTRL|SHIFT', action = wezterm.action.SpawnTab 'CurrentPaneDomain' },
  { key = 'F11', mods = 'NONE', action = wezterm.action.ToggleFullScreen },
}

return config
