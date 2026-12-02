rex.action({
  name = "rex_ui_pick",
  title = "Generic Rex Picker",
  args = {
    title = "string",
    confirm = "string?",
    items = "array",
  },
  run = function(_, args)
    local picked, _ = rex.ui.pick(args)
    return picked
  end,
})
rex.action({
  name = "rex_ui_input",
  title = "Generic Rex Input",
  args = {
    title = "string",
    confirm = "string?",
    items = "array",
  },
  run = function(_, args)
    local input, _ = rex.ui.input(args)
    return input
  end,
})
