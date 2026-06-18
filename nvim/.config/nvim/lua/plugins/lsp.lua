return {
  setup = function()
    local capabilities = require("blink.cmp").get_lsp_capabilities()
    local builtin = require("telescope.builtin")

    local function setup_tool_path()
      local home = vim.env.HOME
      local separator = package.config:sub(1, 1) == "\\" and ";" or ":"
      local preferred_paths = {
        home .. "/.local/bin",
        home .. "/.bun/bin",
        home .. "/go/bin",
        "/opt/homebrew/bin",
        "/opt/homebrew/sbin",
        home .. "/.cargo/bin",
      }
      local mason_bin = home .. "/.local/share/nvim/mason/bin"
      local next_path = {}
      local seen = {}

      local function add(path)
        if path == "" or path == mason_bin or seen[path] or not vim.uv.fs_stat(path) then
          return
        end
        seen[path] = true
        table.insert(next_path, path)
      end

      for _, path in ipairs(preferred_paths) do
        add(path)
      end

      for _, path in ipairs(vim.split(vim.env.PATH or "", separator, { plain = true })) do
        add(path)
      end

      vim.env.PATH = table.concat(next_path, separator)
    end

    setup_tool_path()

    local servers = {
      basedpyright = {},
      bashls = {},
      eslint = {},
      gopls = {},
      lua_ls = {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = {
              globals = { "vim" },
            },
            telemetry = { enable = false },
          },
        },
      },
      ruff = {
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      },
      rust_analyzer = {
        settings = {
          ["rust-analyzer"] = {
            check = {
              command = "clippy",
            },
          },
        },
      },
      svelte = {},
      vtsls = {
        settings = {
          vtsls = {
            autoUseWorkspaceTsdk = true,
          },
        },
      },
    }

    for name, config in pairs(servers) do
      config.capabilities = vim.tbl_deep_extend("force", {}, capabilities, config.capabilities or {})
      vim.lsp.config(name, config)
    end

    vim.lsp.enable(vim.tbl_keys(servers))

    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("telescope-lsp-attach", { clear = true }),
      callback = function(event)
        local buf = event.buf

        vim.keymap.set("n", "grr", builtin.lsp_references, { buffer = buf, desc = "[G]oto [R]eferences" })
        vim.keymap.set("n", "gri", builtin.lsp_implementations, { buffer = buf, desc = "[G]oto [I]mplementation" })
        vim.keymap.set("n", "grd", builtin.lsp_definitions, { buffer = buf, desc = "[G]oto [D]efinition" })
        vim.keymap.set("n", "gO", builtin.lsp_document_symbols, { buffer = buf, desc = "Open Document Symbols" })
        vim.keymap.set("n", "gW", builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = "Open Workspace Symbols" })
        vim.keymap.set("n", "grt", builtin.lsp_type_definitions, { buffer = buf, desc = "[G]oto [T]ype Definition" })
      end,
    })
  end,
}
