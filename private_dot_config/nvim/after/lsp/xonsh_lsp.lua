return {
  cmd = { "xonsh-lsp" },
  filetypes = { "xonsh" },
  root_markers = { ".xonshrc", "xonshrc", ".git" },
  init_options = {
    pythonBackend = "ty",
    -- Optional: pin the ty binary (e.g. from Mason)
    -- pythonBackendCommand = { '/path/to/ty', 'server' },
  },
  settings = {
    environment = {
      python = vim.fn.exepath("python3"),
    },
  },
  on_attach = function(client, bufnr)
    local filepath = vim.api.nvim_buf_get_name(bufnr)
    local dir = vim.fn.fnamemodify(filepath, ":h")
    vim.system(
      { "uv", "python", "find" },
      { text = true, timeout = 1000, cwd = dir },
      vim.schedule_wrap(function(result)
        if not result or not result.stdout then
          return
        end
        local py = result.stdout:match("^%s*(.-)%s*$")
        if py == "" or vim.fn.executable(py) ~= 1 then
          return
        end
        client.settings = vim.tbl_deep_extend("force", client.settings or {}, {
          environment = { python = py },
        })
        client:notify("workspace/didChangeConfiguration", {
          settings = client.settings,
        })
      end)
    )
  end,
}
