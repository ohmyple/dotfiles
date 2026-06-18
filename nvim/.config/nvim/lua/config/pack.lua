local gh = function(repo)
  return "https://github.com/" .. repo
end

local plugin_specs = {
  { src = gh("catppuccin/nvim"), name = "catppuccin", version = "main" },
  { src = gh("nvim-lua/plenary.nvim"), version = "master" },
  { src = gh("nvim-tree/nvim-web-devicons"), version = "master" },
  { src = gh("nvim-telescope/telescope.nvim"), version = "master" },
  { src = gh("nvim-telescope/telescope-fzf-native.nvim"), version = "main" },
  { src = gh("nvim-telescope/telescope-ui-select.nvim"), version = "master" },
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  { src = gh("folke/which-key.nvim"), version = "main" },
  { src = gh("folke/lazydev.nvim"), version = "main" },
  { src = gh("lewis6991/gitsigns.nvim"), version = "main" },
  { src = gh("windwp/nvim-autopairs"), version = "master" },
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  { src = gh("neovim/nvim-lspconfig"), version = "master" },
}

local function notify_failure(name, message)
  vim.schedule(function()
    vim.notify(message or ("vim.pack build failed for " .. name), vim.log.levels.ERROR)
  end)
end

vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("pack-build-hooks", { clear = true }),
  callback = function(event)
    local name = event.data.spec.name
    local kind = event.data.kind

    if kind ~= "install" and kind ~= "update" then
      return
    end

    if name == "telescope-fzf-native.nvim" then
      local result = vim.system({ "make" }, { cwd = event.data.path }):wait()
      if result.code ~= 0 then
        notify_failure(name)
      end
      return
    end

    if name == "nvim-treesitter" then
      if not event.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      local ok, updated = pcall(function()
        return require("nvim-treesitter").update():wait(300000)
      end)
      if not (ok and updated) then
        notify_failure(name, "vim.pack could not update Treesitter parsers")
      end
    end
  end,
})

vim.pack.add(plugin_specs, { confirm = false, load = true })

require("plugins.themes").setup()
require("plugins.which-key").setup()
require("plugins.gitsigns").setup()
require("plugins.telescope").setup()
require("plugins.treesitter").setup()
require("plugins.blink").setup()
require("plugins.autopairs").setup()
require("plugins.lazydev").setup()
require("plugins.lsp").setup()
