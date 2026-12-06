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

-- Smooth 10-Minute Morphing Background (Lofi <-> Kinkade Impasto) + Ctrl+Shift+B Toggle
local BG_LOFI = wezterm.home_dir .. '/.config/terminal-assets/cozy-mocha-bg.gif'
local BG_IMPASTO = wezterm.home_dir .. '/.config/terminal-assets/cozy-mocha-impasto.gif'
local TARGET_OPACITY = 0.62
local PHASE_SECONDS = 600
local MORPH_SECONDS = 60

wezterm.GLOBAL.bg_phase_seconds = PHASE_SECONDS
wezterm.GLOBAL.bg_morph_seconds = MORPH_SECONDS

local function image_layer(path, opacity)
  return {
    source = { File = path },
    width = 'Cover',
    height = 'Cover',
    opacity = opacity,
    hsb = { brightness = 1.25, saturation = 1.12, hue = 1.0 },
    repeat_x = 'NoRepeat',
    repeat_y = 'NoRepeat',
    horizontal_align = 'Center',
    vertical_align = 'Middle',
  }
end

local function build_background(blend)
  local layers = {
    {
      source = { Color = '#1e1e2e' },
      width = '100%',
      height = '100%',
      opacity = 0.72,
    },
  }
  if blend <= 0.001 then
    table.insert(layers, image_layer(BG_LOFI, TARGET_OPACITY))
  elseif blend >= 0.999 then
    table.insert(layers, image_layer(BG_IMPASTO, TARGET_OPACITY))
  else
    local a2 = TARGET_OPACITY * blend
    local a1 = (TARGET_OPACITY * (1.0 - blend)) / (1.0 - a2)
    table.insert(layers, image_layer(BG_LOFI, a1))
    table.insert(layers, image_layer(BG_IMPASTO, a2))
  end
  return layers
end

local function scheduled_blend(now, offset, phase_s, morph_s)
  local hold_s = phase_s - morph_s
  local cycle = (now + offset) % (phase_s * 2)
  if cycle < hold_s then
    return 0.0
  elseif cycle < phase_s then
    local p = (cycle - hold_s) / morph_s
    return 0.5 - 0.5 * math.cos(math.pi * p)
  elseif cycle < phase_s + hold_s then
    return 1.0
  else
    local p = (cycle - (phase_s + hold_s)) / morph_s
    return 0.5 + 0.5 * math.cos(math.pi * p)
  end
end

local function read_state(win_id)
  local store = wezterm.GLOBAL.bg_win_state or {}
  local s = store[tostring(win_id)]
  if not s then
    return { phase_offset = 0, last_q = -1 }
  end
  return s
end

local function write_state(win_id, state)
  local store = wezterm.GLOBAL.bg_win_state or {}
  store[tostring(win_id)] = state
  wezterm.GLOBAL.bg_win_state = store
end

local function apply_blend(window, win_id, state, blend)
  local q = math.floor(blend * 100 + 0.5)
  if q ~= state.last_q then
    state.last_q = q
    window:set_config_overrides({
      background = build_background(q / 100.0),
      window_background_opacity = 0.75 + ((q % 2) * 0.0001),
    })
  end
end

config.background = build_background(scheduled_blend(os.time(), 0, PHASE_SECONDS, MORPH_SECONDS))

local function update_window(window, win_id, now, phase_s, morph_s, hold_s)
  local state = read_state(win_id)
  local blend
  local delay = 1.0

  if state.manual_step ~= nil then
    state.manual_step = state.manual_step + 1
    local p = math.min(1.0, state.manual_step / state.manual_total)
    local u = 0.5 - 0.5 * math.cos(math.pi * p)
    blend = state.manual_from + (state.manual_to - state.manual_from) * u
    if state.manual_step >= state.manual_total then
      blend = state.manual_to
      state.manual_step = nil
      local target_cycle = (blend >= 0.5) and phase_s or 0
      state.phase_offset = (target_cycle - (now % (phase_s * 2))) % (phase_s * 2)
      delay = 1.0
    else
      delay = 0.25
    end
  else
    blend = scheduled_blend(now, state.phase_offset, phase_s, morph_s)
    local cycle = (now + state.phase_offset) % (phase_s * 2)
    if (cycle >= hold_s and cycle < phase_s) or (cycle >= phase_s + hold_s) then
      delay = 0.5
    else
      delay = 1.0
    end
  end

  apply_blend(window, win_id, state, blend)
  write_state(win_id, state)
  return delay
end

local function global_tick(serial)
  if serial ~= (wezterm.GLOBAL.bg_tick_serial or 0) then return end
  wezterm.GLOBAL.bg_tick_heartbeat = os.time()

  local phase_s = wezterm.GLOBAL.bg_phase_seconds or PHASE_SECONDS
  local morph_s = wezterm.GLOBAL.bg_morph_seconds or MORPH_SECONDS
  local hold_s = phase_s - morph_s

  local next_delay = 1.0
  local gui = wezterm.gui
  if gui then
    local now = os.time()
    local wins = gui.gui_windows()
    for _, window in ipairs(wins) do
      local ok, win_id = pcall(function() return window:window_id() end)
      if ok and win_id then
        local d = update_window(window, win_id, now, phase_s, morph_s, hold_s)
        if d < next_delay then
          next_delay = d
        end
      end
    end
  end

  if serial ~= (wezterm.GLOBAL.bg_tick_serial or 0) then return end
  wezterm.time.call_after(next_delay, function()
    global_tick(serial)
  end)
end

local function ensure_global_ticker(source)
  if not wezterm.gui then return end
  local now = os.time()
  local hb = wezterm.GLOBAL.bg_tick_heartbeat or 0
  if (now - hb) < 3 then return end
  wezterm.GLOBAL.bg_tick_heartbeat = now
  local serial = (wezterm.GLOBAL.bg_tick_serial or 0) + 1
  wezterm.GLOBAL.bg_tick_serial = serial
  wezterm.time.call_after(0.25, function()
    global_tick(serial)
  end)
end

if wezterm.gui then
  ensure_global_ticker('top-level')
end

wezterm.on('update-status', function(window, pane)
  ensure_global_ticker('update-status')
end)

wezterm.on('window-config-reloaded', function(window, pane)
  ensure_global_ticker('window-config-reloaded')
end)

wezterm.on('window-focus-changed', function(window, pane)
  ensure_global_ticker('window-focus-changed')
end)

local function start_manual_morph(window)
  local ok, win_id = pcall(function() return window:window_id() end)
  if not ok or not win_id then return end
  local phase_s = wezterm.GLOBAL.bg_phase_seconds or PHASE_SECONDS
  local morph_s = wezterm.GLOBAL.bg_morph_seconds or MORPH_SECONDS
  local hold_s = phase_s - morph_s
  local now = os.time()
  local state = read_state(win_id)
  local cur
  if state.manual_step ~= nil then
    local p = math.min(1.0, state.manual_step / state.manual_total)
    local u = 0.5 - 0.5 * math.cos(math.pi * p)
    cur = state.manual_from + (state.manual_to - state.manual_from) * u
  else
    cur = scheduled_blend(now, state.phase_offset, phase_s, morph_s)
  end
  state.manual_from = cur
  state.manual_to = (cur >= 0.5) and 0.0 or 1.0
  state.manual_step = 0
  state.manual_total = 16
  write_state(win_id, state)

  wezterm.GLOBAL.bg_tick_heartbeat = now
  local serial = (wezterm.GLOBAL.bg_tick_serial or 0) + 1
  wezterm.GLOBAL.bg_tick_serial = serial
  update_window(window, win_id, now, phase_s, morph_s, hold_s)
  wezterm.time.call_after(0.25, function()
    global_tick(serial)
  end)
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
  font = wezterm.font({ family = 'Segoe UI', weight = 'DemiBold' }),
  font_size = 9.5,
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
    title = 'îšƒ PowerShell'
  end
  return ' ' .. title .. ' '
end)

config.keys = {
  { key = 'd', mods = 'ALT|SHIFT', action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '-', mods = 'ALT|SHIFT', action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'w', mods = 'CTRL|SHIFT', action = wezterm.action.CloseCurrentPane { confirm = false } },
  { key = 't', mods = 'CTRL|SHIFT', action = wezterm.action.SpawnTab 'CurrentPaneDomain' },
  { key = 'F11', mods = 'NONE', action = wezterm.action.ToggleFullScreen },
  { key = 'b', mods = 'CTRL|SHIFT', action = wezterm.action_callback(function(window, pane) start_manual_morph(window) end) },
}

return config
