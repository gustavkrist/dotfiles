local TERMINAL_CREATOR = "com.superlogical.terminal"
local SHELL_FLAVOR = "com.superlogical.terminal.shell"

local function layer_has_block(layer, block_id)
  for _, block in ipairs(layer.blocks or {}) do
    if block.block_id == block_id then
      return true
    end
  end
  return false
end

local function is_visible_floating(layer)
  return layer.kind == "floating" and layer.state ~= "minimized"
end

local function floating_layer_for(view, block_id)
  local windows = view.windows or {}

  -- Use the window that holds the block, or the active window when the block isn't known.
  local window = nil
  if block_id ~= nil then
    for _, candidate in ipairs(windows) do
      for _, layer in ipairs(candidate.layers or {}) do
        if layer_has_block(layer, block_id) then
          window = candidate
          break
        end
      end
      if window ~= nil then
        break
      end
    end
  end
  if window == nil then
    for _, candidate in ipairs(windows) do
      if candidate.window_id == view.active_window_id then
        window = candidate
        break
      end
    end
  end
  if window == nil then
    return nil
  end

  local layers = window.layers or {}

  -- Prefer the floating layer that holds the focused block.
  if block_id ~= nil then
    for _, layer in ipairs(layers) do
      if is_visible_floating(layer) and layer_has_block(layer, block_id) then
        return layer
      end
    end
  end

  -- Otherwise center the frontmost visible floating layer.
  for i = #layers, 1, -1 do
    if is_visible_floating(layers[i]) then
      return layers[i]
    end
  end
  return nil
end

rex.action({
  name = "center_floating_pane",
  title = "Center Floating Pane",
  description = "Move the floating pane to the center of its window without resizing it.",
  keywords = "float layer window position",
  run = function(ctx, args)
    local view, err = rex.session.view({})
    if view == nil then
      error(err, 0)
    end

    local layer = floating_layer_for(view, ctx.block_id)
    if layer == nil or layer.bounds == nil or #layer.bounds < 4 then
      return nil
    end

    local w, h = layer.bounds[3], layer.bounds[4]
    if w <= 0 or h <= 0 then
      return nil
    end

    local bounds = { (1 - w) / 2, (1 - h) / 2, w, h }
    local result, resize_err = rex.session.resize_layer({
      layer_id = layer.layer_id,
      bounds = bounds,
    })
    if result == nil then
      error(resize_err, 0)
    end

    return { layer_id = layer.layer_id, bounds = bounds }
  end,
})

local function shell_quote(value)
  return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

rex.action({
  name = "open_scrollback",
  title = "Open Scrollback in NVIM",
  description = "Open the terminal scrollback in a read-only Neovim window",
  run = function(ctx, args)
    if ctx.session_id == nil or ctx.block_id == nil then
      error("Run this action from a terminal block", 0)
    end

    -- The terminal block runs an argv, not a shell, so wrap the capture and
    -- Neovim in sh to connect them with a pipe. --format=vt keeps the escape
    -- sequences; Neovim reads the result from stdin because of the final -.
    local command = table.concat({
      "rex capture",
      "-s " .. shell_quote(ctx.session_id),
      "-b " .. shell_quote(ctx.block_id),
      "--format=vt",
      "--trim",
      "--unwrap",
      [[| nvim -u NONE -R -M -c 'lua require("util.kitty").pager(100000, 100000, 100000)' -]],
    }, " ")

    local result, err = rex.session.new_layer({
      session_id = ctx.session_id,
      bounds = { 0, 0, 1, 1 },
      focus = true,
      layout = {
        block = {
          flavor = "com.superlogical.terminal.shell",
          options = {
            command = { "/bin/sh", "-c", command },
          },
        },
      },
    })
    if result == nil then
      error(err, 0)
    end
    return result
  end,
})

rex.action({
  name = "changelog",
  title = "Show Rex changelog",
  args = { num_logs = "number?" },
  run = function(ctx, args)
    local cmd
    if args.num_logs then
      cmd = { "rex-changelog", tostring(num_logs) }
    else
      cmd = { "rex-changelog" }
    end

    if ctx.block_id == nil then
      error("Run this action from a terminal block", 0)
    end
    local result, err = rex.session.new_layer({
      session_id = ctx.session_id,
      bounds = { 0.05, 0.05, 0.9, 0.9 },
      focus = true,
      layout = {
        block = {
          flavor = "com.superlogical.terminal.shell",
          options = {
            command = cmd,
          },
        },
      },
    })
    if result == nil then
      error(err, 0)
    end
    return result
  end,
})

-- pwd reports a file:// URL when the shell used OSC 7, and a plain path otherwise.
local function pwd_path(pwd)
  local path = pwd:match("^file://[^/]*(/.*)$")
  if path == nil then
    return pwd
  end

  return (path:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end))
end

-- Read the working directory of a terminal, preferring the foreground process
-- over the directory the shell last reported.
local function block_cwd(block_id)
  if block_id == nil then
    return nil
  end

  local process = rex.block.call(TERMINAL_CREATOR, "process", { block_id = block_id })
  if process ~= nil then
    local foreground = process.foreground or process.child
    if foreground ~= nil and foreground.cwd ~= nil and foreground.cwd ~= "" then
      return foreground.cwd
    end
  end

  local pwd = rex.block.call(TERMINAL_CREATOR, "pwd", { block_id = block_id })
  if pwd ~= nil and pwd.pwd ~= nil and pwd.pwd ~= "" then
    return pwd_path(pwd.pwd)
  end

  return nil
end

-- Find the working directory of a window, checking its focused block first and
-- then its other blocks, since a block may not be a terminal.
local function window_cwd(window)
  if window == nil then
    return nil
  end

  local block_ids = {}
  for _, layer in ipairs(window.layers or {}) do
    for _, block in ipairs(layer.blocks or {}) do
      if block.block_id ~= nil then
        block_ids[#block_ids + 1] = block.block_id
      end
    end
  end

  -- Check the focused block before the rest.
  local cwd = block_cwd(window.focused_block_id)
  if cwd ~= nil then
    return cwd
  end

  for _, block_id in ipairs(block_ids) do
    if block_id ~= window.focused_block_id then
      cwd = block_cwd(block_id)
      if cwd ~= nil then
        return cwd
      end
    end
  end

  return nil
end

local function new_tab(ctx)
  local view = rex.session.view({})
  local active_window
  local next_window
  for i, w in ipairs(view.windows or {}) do
    if w.window_id == view.active_window_id then
      active_window = w
      next_window = view.windows[i + 1]
      break
    end
  end

  -- Start the new tab where the active one is working.
  local cwd = window_cwd(active_window) or block_cwd(ctx.block_id)
  local options = {}
  if cwd ~= nil then
    options.cwd = cwd
  end

  local new, err = rex.session.new_window({
    layout = rex.layout.block({ flavor = SHELL_FLAVOR, options = options }),
  })
  if new == nil then
    error(err, 0)
  end
  if next_window then
    rex.session.move_window({
      window_id = new.window_id,
      before_window_id = next_window.window_id,
    })
  end

  -- Rex.app tracks its own selected tab and does not follow the server's
  -- active_window_id. Queue a client action to switch the visible tab, after
  -- giving the app time to receive the new window from the server.
  if ctx.client_id ~= nil then
    rex.exec({ "/bin/sleep", "0.1" })
    rex.client.queue("session.select", {
      session_id = ctx.session_id,
      window_id = new.window_id,
    })
  end
  return true
end

rex.action({
  name = "create_new_tab_next",
  title = "Create new tab next to current one",
  run = new_tab,
})

rex.action({
  name = "create_named_session",
  title = "Create a new session with given name",
  run = function()
    local name, _ = rex.ui.input({ title = "Session name" })
    if name then
      local res = rex.call("session.create", {
        label = name,
        initial_windows = {
          {
            layout = {
              block = {
                flavor = SHELL_FLAVOR,
              },
            },
          },
        },
      })
      if res and res.session_id then
        rex.client.queue("session.select", {session_id = res.session_id})
      end
    end
  end,
})
