return {
  setup = function()
    require("catppuccin").setup({
      flavour = "mocha",
      integrations = {
        telescope = true,
        gitsigns = true,
      },
    })
    vim.cmd.colorscheme("catppuccin")
  end,
}
