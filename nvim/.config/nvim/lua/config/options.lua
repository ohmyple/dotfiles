local opt = vim.opt

opt.number = true
opt.relativenumber = true

-- Disable mouse
opt.mouse = ""

-- Indenting
opt.shiftwidth = 4
opt.autoindent = true
opt.smartindent = true
opt.tabstop = 4
opt.expandtab = true

-- Case-insensitive for searching
opt.ignorecase = true
opt.smartcase = true

opt.signcolumn = "yes"

-- Decrease update time and mapped sequence wait time
opt.updatetime = 250
opt.timeoutlen = 300

vim.filetype.add({
  extension = {
    gotmpl = "gotmpl",
  },
})

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  signs = true,
  underline = true,
  update_in_insert = false,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})
