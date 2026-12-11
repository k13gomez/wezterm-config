local wezterm = require 'wezterm'

local M = {}

function M.apply_to_config(config)
  config.window_close_confirmation = 'NeverPrompt'
  -- Simple fullscreen shifts down when the menu bar comes back on focus loss.
  config.native_macos_fullscreen_mode = true

  wezterm.on('gui-startup', function(cmd)
    -- macOS names the laptop panel "Built-in ...". Any other screen is external.
    local external
    for name, screen in pairs(wezterm.gui.screens().by_name) do
      if not name:find('^Built%-in')
        and (not external or screen.width * screen.height > external.width * external.height) then
        external = screen
      end
    end

    local args = cmd or {}
    if external then
      -- Offset from the corner. At (0, 0) macOS moves the window to the laptop screen.
      args.position = { x = 100, y = 100, origin = { Named = external.name } }
    end
    local _, _, window = wezterm.mux.spawn_window(args)
    window:gui_window():toggle_fullscreen()
  end)
end

return M
