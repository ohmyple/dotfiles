return {
  setup = function()
    local treesitter = require("nvim-treesitter")
    local parsers = {
      "json",
      "yaml",
      "python",
      "markdown",
      "markdown_inline",
      "bash",
      "lua",
      "vim",
      "vimdoc",
      "query",
      "gitignore",
      "c",
      "go",
      "svelte",
      "html",
      "css",
      "javascript",
      "typescript",
    }

    treesitter.setup()
    treesitter.install(parsers)

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
      callback = function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        if not lang then
          return
        end
        local ok, added = pcall(vim.treesitter.language.add, lang)
        if not (ok and added) then
          return
        end
        vim.treesitter.start(event.buf, lang)
        vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
    })
  end,
}
