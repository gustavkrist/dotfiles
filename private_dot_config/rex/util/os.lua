local M = {}

function M.is_windows()
  return package.config:sub(1,1) == "\\"
end

function M.get_home()
  return os.getenv("HOME") or os.getenv("USERPROFILE")
end

return M
