return {
  {
    "ionide/Ionide-vim",
    firenvim = false,
    init = function()
      -- vim.cmd("let g:fsharp#lsp_auto_setup = 0")
      vim.g["fsharp#exclude_project_directories"] = {"paket-files"}
      vim.g["fsharp#lsp_codelens"] = 0
    end,
    ft = { "fsharp" },
  },
}
