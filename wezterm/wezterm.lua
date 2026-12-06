local wezterm = require 'wezterm'
local config = wezterm.config_builder()
local is_mac = wezterm.target_triple:find('darwin') ~= nil

-- Shell & Startup
if not is_mac then
  config.default_prog = { 'pwsh.exe', '-NoLogo' }
end
config.default_cwd = wezterm.home_dir
config.max_fps = 60

-- Typography & Palette
config.color_scheme = 'Catppuccin Mocha'
if is_mac then
  config.font = wezterm.font_with_fallback({ 'JetBrainsMono Nerd Font', 'JetBrainsMono NF' })
  config.font_size = 13.0
else
  config.font = wezterm.font('JetBrainsMono NF')
  config.font_size = 10.0
end
config.line_height = 1.0
config.default_cursor_style = 'SteadyBar'

-- Frosted Acrylic / Native Blur Title Bar
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
config.integrated_title_button_style = is_mac and 'MacOsNative' or 'Windows'
config.initial_cols = 130
config.initial_rows = 30
config.window_background_opacity = 0.75
if is_mac then
  config.macos_window_background_blur = 25
else
  config.win32_system_backdrop = 'Acrylic'
end
config.window_padding = {
  left = 20,
  right = 20,
  top = 14,
  bottom = 18,
}

-- Smooth 10-Minute Morphing Background (Lofi <-> Kinkade Impasto) + Ctrl+Shift+B Toggle
local ASSETS_DIR = wezterm.home_dir .. '/.config/terminal-assets/'
local MODES = {
  lofi       = ASSETS_DIR .. 'cozy-mocha-bg.gif',
  to_impasto = ASSETS_DIR .. 'cozy-morph-to-impasto.gif',
  impasto    = ASSETS_DIR .. 'cozy-mocha-impasto.gif',
  to_lofi    = ASSETS_DIR .. 'cozy-morph-to-lofi.gif',
}
local TARGET_OPACITY = 0.62
local PHASE_SECONDS = 600
local MORPH_SECONDS = 4

wezterm.GLOBAL.bg_phase_seconds = PHASE_SECONDS

local function build_background(mode)
  local path = MODES[mode] or MODES.lofi
  return {
    {
      source = { Color = '#1e1e2e' },
      width = '100%',
      height = '100%',
      opacity = 0.72,
    },
    {
      source = { File = path },
      width = 'Cover',
      height = 'Cover',
      opacity = TARGET_OPACITY,
      hsb = { brightness = 1.25, saturation = 1.12, hue = 1.0 },
      repeat_x = 'NoRepeat',
      repeat_y = 'NoRepeat',
      horizontal_align = 'Center',
      vertical_align = 'Middle',
    },
  }
end

local function scheduled_mode(now, offset, phase_s)
  local hold_s = phase_s - MORPH_SECONDS
  local cycle = (now + offset) % (phase_s * 2)
  if cycle < hold_s then
    return 'lofi'
  elseif cycle < phase_s then
    return 'to_impasto'
  elseif cycle < phase_s + hold_s then
    return 'impasto'
  else
    return 'to_lofi'
  end
end

local function read_state(win_id)
  local store = wezterm.GLOBAL.bg_win_state or {}
  local s = store[tostring(win_id)]
  if not s then
    return { phase_offset = 0, last_mode = '' }
  end
  return {
    phase_offset = s.phase_offset or 0,
    last_mode = s.last_mode or '',
    manual_target = s.manual_target,
    manual_until = s.manual_until,
  }
end

local function write_state(win_id, state)
  local store = wezterm.GLOBAL.bg_win_state or {}
  store[tostring(win_id)] = state
  wezterm.GLOBAL.bg_win_state = store
end

local function update_window(window, win_id, now, phase_s)
  local state = read_state(win_id)
  local mode

  if state.manual_target ~= nil then
    if now >= state.manual_until then
      mode = state.manual_target
      local target_cycle = (mode == 'impasto') and phase_s or 0
      state.phase_offset = (target_cycle - (now % (phase_s * 2))) % (phase_s * 2)
      state.manual_target = nil
      state.manual_until = nil
    else
      mode = (state.manual_target == 'impasto') and 'to_impasto' or 'to_lofi'
    end
  else
    mode = scheduled_mode(now, state.phase_offset, phase_s)
  end

  local changed = (mode ~= state.last_mode)
  state.last_mode = mode
  write_state(win_id, state)

  if changed then
    window:set_config_overrides({
      background = build_background(mode),
    })
  end
end

config.background = build_background(scheduled_mode(os.time(), 0, PHASE_SECONDS))

local function global_tick(serial)
  if serial ~= (wezterm.GLOBAL.bg_tick_serial or 0) then return end
  wezterm.GLOBAL.bg_tick_heartbeat = os.time()

  local phase_s = wezterm.GLOBAL.bg_phase_seconds or PHASE_SECONDS
  local gui = wezterm.gui
  if gui then
    local now = os.time()
    for _, window in ipairs(gui.gui_windows()) do
      local ok, win_id = pcall(function() return window:window_id() end)
      if ok and win_id then
        update_window(window, win_id, now, phase_s)
      end
    end
  end

  if serial ~= (wezterm.GLOBAL.bg_tick_serial or 0) then return end
  wezterm.time.call_after(1.0, function()
    global_tick(serial)
  end)
end

local function ensure_global_ticker()
  if not wezterm.gui then return end
  local now = os.time()
  local hb = wezterm.GLOBAL.bg_tick_heartbeat or 0
  if (now - hb) < 3 then return end
  wezterm.GLOBAL.bg_tick_heartbeat = now
  local serial = (wezterm.GLOBAL.bg_tick_serial or 0) + 1
  wezterm.GLOBAL.bg_tick_serial = serial
  wezterm.time.call_after(0.5, function()
    global_tick(serial)
  end)
end

wezterm.on('update-status', function(window, pane)
  ensure_global_ticker()
end)

wezterm.on('window-config-reloaded', function(window, pane)
  ensure_global_ticker()
end)

wezterm.on('window-focus-changed', function(window, pane)
  ensure_global_ticker()
end)

local function start_manual_morph(window)
  local ok, win_id = pcall(function() return window:window_id() end)
  if not ok or not win_id then return end
  local phase_s = wezterm.GLOBAL.bg_phase_seconds or PHASE_SECONDS
  local now = os.time()
  local state = read_state(win_id)
  local cur_mode = (state.last_mode ~= '' and state.last_mode) or scheduled_mode(now, state.phase_offset, phase_s)
  local currently_impasto = (cur_mode == 'impasto' or cur_mode == 'to_impasto')
  state.manual_target = currently_impasto and 'lofi' or 'impasto'
  state.manual_until = now + MORPH_SECONDS
  write_state(win_id, state)

  ensure_global_ticker()
  update_window(window, win_id, now, phase_s)
end

wezterm.on('user-var-changed', function(window, pane, name, value)
  if name == 'BG_TOGGLE' then
    start_manual_morph(window)
  end
end)

-- Frosted Dark Translucent Title/Tab Bar
config.use_fancy_tab_bar = true
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = false
config.show_new_tab_button_in_tab_bar = true
config.tab_max_width = 28

config.window_frame = {
  font = wezterm.font({ family = is_mac and 'SF Pro Text' or 'Segoe UI', weight = 'DemiBold' }),
  font_size = is_mac and 12.0 or 9.5,
  active_titlebar_bg = 'none',
  inactive_titlebar_bg = 'none',
}

config.colors = {
  tab_bar = {
    active_tab = { bg_color = 'rgba(30, 30, 46, 0.85)', fg_color = '#cdd6f4' },
    inactive_tab = { bg_color = 'rgba(24, 24, 37, 0.35)', fg_color = '#a6adc8' },
    inactive_tab_hover = { bg_color = 'rgba(49, 50, 68, 0.70)', fg_color = '#cdd6f4' },
    new_tab = { bg_color = 'none', fg_color = '#a6adc8' },
    new_tab_hover = { bg_color = 'rgba(49, 50, 68, 0.70)', fg_color = '#cdd6f4' },
  },
}

wezterm.on('format-tab-title', function(tab, tabs, panes, cfg, hover, max_width)
  local title = tab.active_pane.title
  local base = title:match('[^\\/]+$') or title
  if base:lower() == 'pwsh.exe' or base:lower() == 'powershell.exe' then
    title = 'PowerShell'
  elseif base == 'zsh' or base == '-zsh' then
    title = 'zsh'
  end
  return ' ' .. title .. ' '
end)

if is_mac then
  config.keys = {
    { key = 'd', mods = 'CMD|SHIFT', action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' } },
    { key = '-', mods = 'CMD|SHIFT', action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' } },
    { key = 'w', mods = 'CMD', action = wezterm.action.CloseCurrentPane { confirm = false } },
    { key = 't', mods = 'CMD', action = wezterm.action.SpawnTab 'CurrentPaneDomain' },
    { key = 'f', mods = 'CMD|CTRL', action = wezterm.action.ToggleFullScreen },
    { key = 'b', mods = 'CMD|SHIFT', action = wezterm.action_callback(function(window, pane) start_manual_morph(window) end) },
  }
else
  config.keys = {
    { key = 'd', mods = 'ALT|SHIFT', action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' } },
    { key = '-', mods = 'ALT|SHIFT', action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' } },
    { key = 'w', mods = 'CTRL|SHIFT', action = wezterm.action.CloseCurrentPane { confirm = false } },
    { key = 't', mods = 'CTRL|SHIFT', action = wezterm.action.SpawnTab 'CurrentPaneDomain' },
    { key = 'F11', mods = 'NONE', action = wezterm.action.ToggleFullScreen },
    { key = 'b', mods = 'CTRL|SHIFT', action = wezterm.action_callback(function(window, pane) start_manual_morph(window) end) },
  }
end

return config
