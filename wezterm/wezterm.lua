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

-- Integrated Top Bar + Windows 11 Acrylic Backdrop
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
    source = { File = wezterm.home_dir .. '/.config/terminal-assets/cozy-mocha-bg.gif' },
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

-- Minimal Integrated Top Bar with Rounded Pill Tabs
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = false
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 28
config.colors = {
  tab_bar = {
    background = '#181825',
  },
}

config.tab_bar_style = {
  window_hide = wezterm.format({
    { Background = { Color = '#181825' } },
    { Foreground = { Color = '#a6adc8' } },
    { Text = ' ─ ' },
  }),
  window_hide_hover = wezterm.format({
    { Background = { Color = '#313244' } },
    { Foreground = { Color = '#cdd6f4' } },
    { Text = ' ─ ' },
  }),
  window_maximize = wezterm.format({
    { Background = { Color = '#181825' } },
    { Foreground = { Color = '#a6adc8' } },
    { Text = ' □ ' },
  }),
  window_maximize_hover = wezterm.format({
    { Background = { Color = '#313244' } },
    { Foreground = { Color = '#cdd6f4' } },
    { Text = ' □ ' },
  }),
  window_close = wezterm.format({
    { Background = { Color = '#181825' } },
    { Foreground = { Color = '#a6adc8' } },
    { Text = ' × ' },
  }),
  window_close_hover = wezterm.format({
    { Background = { Color = '#f38ba8' } },
    { Foreground = { Color = '#11111b' } },
    { Text = ' × ' },
  }),
}

local SOLID_LEFT_ROUND = utf8.char(0xe0b6)
local SOLID_RIGHT_ROUND = utf8.char(0xe0b4)

wezterm.on('format-tab-title', function(tab, tabs, panes, cfg, hover, max_width)
  local bg = '#181825'
  local pill_bg = '#313244'
  local pill_fg = '#cdd6f4'
  if tab.is_active then
    pill_bg = '#cba6f7'
    pill_fg = '#11111b'
  elseif hover then
    pill_bg = '#45475a'
  end

  local title = tab.active_pane.title
  local base = title:match('[^\\/]+$') or title
  if base:lower() == 'pwsh.exe' or base:lower() == 'powershell.exe' then
    title = ' PowerShell'
  end
  if wezterm.column_width(title) > max_width - 6 then
    title = wezterm.truncate_right(title, max_width - 6)
  end

  return {
    { Background = { Color = bg } },
    { Foreground = { Color = pill_bg } },
    { Text = ' ' .. SOLID_LEFT_ROUND },
    { Background = { Color = pill_bg } },
    { Foreground = { Color = pill_fg } },
    { Attribute = { Intensity = tab.is_active and 'Bold' or 'Normal' } },
    { Text = ' ' .. title .. ' ' },
    { Background = { Color = bg } },
    { Foreground = { Color = pill_bg } },
    { Text = SOLID_RIGHT_ROUND },
  }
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
