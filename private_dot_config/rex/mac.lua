local M = {}

function M.setup(mod)
  -- Plugins
  local fingers_bin = os.getenv("HOME") .. "/.config/rex/plugins/rex-fingers/bin/rex-fingers"
  local fingers = require("plugins.rex-fingers.lua.rex-fingers")
  fingers.setup({
    binary = fingers_bin,
    key = mod .. "space",
    window_key = mod .. "alt+space",
    overlay = "pane",
    flash = true,
    follow_scroll = false,
  })
end

return M
