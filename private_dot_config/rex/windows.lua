local M = {}

function M.setup(_)
  rex.unbind("alt+enter")
  rex.unbind("ctrl+,")
  rex.unbind("ctrl+-")
  rex.unbind("ctrl+=")
  rex.unbind("ctrl+[")
  rex.unbind("ctrl+]")
  rex.unbind("ctrl+d")
  rex.unbind("ctrl+f")
  rex.unbind("ctrl+g")
  rex.unbind("ctrl+n")
  rex.unbind("ctrl+p")
  rex.unbind("ctrl+v")
end

return M
