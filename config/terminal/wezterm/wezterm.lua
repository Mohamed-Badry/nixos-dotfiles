local wezterm = require 'wezterm'
local config = wezterm.config_builder()

local function is_local_host(host)
  return not host or host == '' or host == 'localhost' or host == wezterm.hostname()
end

local function parse_fragment_location(fragment)
  if not fragment or fragment == '' then
    return nil, nil
  end
  local line, col = fragment:match('^[Ll]?(%d+)[Cc:](%d+)')
  if line then
    return line, col
  end
  line = fragment:match('^[Ll]?(%d+)')
  return line, nil
end

local function should_open_in_helix(path)
  local ok, stdout = wezterm.run_child_process { 'xdg-mime', 'query', 'filetype', path }
  if not ok or not stdout then
    return false
  end
  local mime = stdout:gsub('%s+$', '')
  if mime == '' or mime == 'inode/directory' then
    return false
  end

  local def_ok, def_out = wezterm.run_child_process { 'xdg-mime', 'query', 'default', mime }
  local default_app = (def_ok and def_out) and def_out:gsub('%s+$', '') or ''
  if default_app == 'helix.desktop' or default_app == 'Helix.desktop' then
    return true
  end

  return default_app == '' and mime:match('^text/') ~= nil and mime ~= 'text/html'
end

wezterm.on('open-uri', function(_window, _pane, uri)
  local ok, url = pcall(wezterm.url.parse, uri)
  if not ok or not url or url.scheme ~= 'file' or not is_local_host(url.host) then
    return
  end

  local path = url.file_path
  if not path or path == '' then
    return
  end

  local line, col = parse_fragment_location(url.fragment)

  if not line then
    local base, l, c = path:match('^(.+):(%d+):(%d+)$')
    if not base then
      base, l = path:match('^(.+):(%d+)$')
    end
    if base then
      local f = io.open(path, 'rb')
      if f then
        f:close()
      else
        path, line, col = base, l, c
      end
    end
  end

  if not should_open_in_helix(path) then
    return
  end

  local target = path
  if line then
    target = col and (path .. ':' .. line .. ':' .. col) or (path .. ':' .. line)
  end

  wezterm.background_child_process {
    wezterm.executable_dir .. '/wezterm',
    'start',
    '--',
    'hx',
    target,
  }
  return false
end)

config.bidi_enabled = true
config.bidi_direction = 'AutoLeftToRight'
config.font = wezterm.font_with_fallback {
  'JetBrainsMono Nerd Font',
  'Kawkab Mono',
  'DejaVu Sans Mono',
}
config.font_size = 12.0
config.window_background_opacity = 0.85
config.window_decorations = 'NONE'
config.enable_tab_bar = false
config.initial_cols = 120
config.initial_rows = 35
config.window_close_confirmation = 'NeverPrompt'
config.color_scheme = 'Noctalia'
config.default_prog = { 'brush' }
return config
