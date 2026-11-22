-- Wezterm configuration.

-- Pull in the wezterm API
local wezterm = require 'wezterm'

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices

-- Launch
config.default_prog = { 'fish', '-c', 'tmux-init' }
-- config.default_prog = { 'fish', '-c', 'tmuxp load -y ~/.config/tmux/layouts/tmuxp/main.yaml' }
-- config.default_prog = { 'tmuxp', 'load', '-y', '~/.config/tmux/layouts/tmuxp/main.yaml' }
-- config.default_prog = { 'tmux', 'new-session', '-A', '-s', 'main' }
-- config.default_prog = { 'zellij', 'attach', '-c', 'main' }
-- config.enable_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.window_close_confirmation = 'NeverPrompt'

-- Wayland
--config.enable_wayland = false  -- Force xWayland

-- SSH
config.mux_enable_ssh_agent = false;

-- Theming
config.term = "xterm-256color"
config.font = wezterm.font_with_fallback {
  'HackGen35 Console NF',
  'M PLUS 1 Code',
  'Font Awesome 6 Free',
  'Font Awesome 6 Brands',
}
config.font_size = 12.0
config.color_scheme = "Catppuccin Mocha"
config.window_padding = {
  left = '0.5cell',
  right = '0.5cell',
  top = '0.25cell',
  bottom = '0.25cell',
}

config.warn_about_missing_glyphs = false;

-- Keybinds
config.keys = {
  -- Disable accidental zoom-in
  {
    key = '=',
    mods = 'CTRL',
    action = wezterm.action.DisableDefaultAssignment,
  },
  -- Disable accidental zoom-out
  {
    key = '-',
    mods = 'CTRL',
    action = wezterm.action.DisableDefaultAssignment,
  },
}

-- Temp bug fix
config.front_end = 'WebGpu'

-- Make title wezterm
wezterm.on('format-window-title', function()
  local title = 'wezterm'
  -- some logic here
  return title
end)

-- CENTER

function set_default (t, d)
  local mt = {__index = function () return d end}
  setmetatable(t, mt)
end

-- Choose padding based on window size
function compute_padding(window, cfg_padding)
  -- Get window size and corresponding padding
  local w = cfg_padding.w[window:get_dimensions().pixel_width]
  local h = cfg_padding.h[window:get_dimensions().pixel_height]

  -- Set padding
  local overrides = window:get_config_overrides() or {}
  overrides.window_padding = {
    left = w.left,
    right = w.right,
    top = h.top,
    bottom = h.bottom,
  }
  window:set_config_overrides(overrides)
end

-- [[ Config Start ]]

local padding_table = { w = {}, h = {} }
-- Fullscreen
padding_table.w[1920] = { left = 0, right = 0 }
padding_table.h[1080] = { top = 4, bottom = 5 }

-- Full
padding_table.w[1914] = { left = 2, right = 2 }
padding_table.h[1074] = { top = 1, bottom = 2 }

-- Half
padding_table.w[954] = { left = 2, right = 2 }
padding_table.h[534] = { top = 4, bottom = 5 }

set_default(padding_table.w, { left = 0, right = 0 })
set_default(padding_table.h, { top = 0, bottom = 0 })

-- [[ Config End ]]

-- Center on window resize.
wezterm.on("window-resized", function(window)
  util.compute_padding(window, padding_table)
end);

-- Handle urls surrounded by parenthesis.
-- Example:
-- https://hachha.dev
-- [foo](https://hachha.dev)
-- ["https://hachha.dev"](https://hachha.dev)
-- 'https://hachha.dev'
-- "https://hachha.dev"
config.hyperlink_rules = {
  -- Matches: a URL in parens: (URL)
  {
    regex = '\\((\\w+://\\S+)\\)',
    format = '$1',
    highlight = 1,
  },
  -- Matches: a URL in brackets: [URL]
  {
    regex = '\\[(\\w+://\\S+)\\]',
    format = '$1',
    highlight = 1,
  },
  -- Matches: a URL in curly braces: {URL}
  {
    regex = '\\{(\\w+://\\S+)\\}',
    format = '$1',
    highlight = 1,
  },
  -- Matches: a URL in angle brackets: <URL>
  {
    regex = '<(\\w+://\\S+)>',
    format = '$1',
    highlight = 1,
  },
  -- Implicit mailto link
  {
    regex = '\\b\\w+@[\\w-]+(\\.[\\w-]+)+\\b',
    format = 'mailto:$0',
  },
  -- Quoted link
  {
    regex = '"(\\w+://\\S+)"',
    format = '$1',
    highlight = 1,
  },
  -- Quoted link.
  {
    regex = '\'(\\w+://\\S+)\'',
    format = '$1',
    highlight = 1,
  },
  -- Markdown link.
  {
    regex = '[(\\w+://\\S+)]\\(.*\\)',
    format = '$1',
    highlight = 1,
  },
  -- Default handling.
  -- https://github.com/wezterm/wezterm/issues/3803
  {
    regex = [[\b\w+://(?:[^\s()<>"'`]|\((?:[^\s()<>]|\([^\s()<>]*\))*\))*(?:[\w/#=&%~+-]|\((?:[^\s()<>]|\([^\s()<>]*\))*\))]],
    format = '$0',
  },
  {
    regex = [[\b[\w.+-]+@[\w-]+(\.[\w-]+)+\b(?!:)]],
    format = 'mailto:$0',
  },
}

-- Automatically reload:
config.automatically_reload_config = true

return config
