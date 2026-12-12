local lsp_flags = {
  debounce_text_changes = 150,
}

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("config_lsp_keymaps", { clear = true }),
  callback = function(args)
    local bufnr = args.buf
    vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, { buffer = bufnr })
    vim.keymap.set("n", "<C-space>", vim.lsp.buf.hover, { buffer = bufnr })
    vim.keymap.set("n", "<leader>ff", function() vim.lsp.buf.format { async = true } end,
      { buffer = bufnr, desc = "[LSP] format" })
    vim.keymap.set("n", "<leader>dr", vim.lsp.buf.rename, { buffer = bufnr, desc = "[LSP] rename" })
  end,
})

return {
  {
    "neovim/nvim-lspconfig",
    config = function()
      --- Add additional capabilities supported by nvim-cmp
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- Local prototype: rebuild this binary after changing cue-lsp.
      local cue_store = vim.fs.normalize(vim.fn.fnamemodify(
        vim.env.CUE_STORE or (vim.env.HOME .. "/cue"), ":p"
      )):gsub("/+$", "")
      vim.lsp.config.cue_lsp = {
        cmd = {
          "/home/pl/code/palekiwi-labs/cue/worktrees/cue-lsp-prototype/target/debug/cue-lsp",
          "--store", cue_store,
        },
        filetypes = { "markdown" },
        root_dir = function(bufnr, on_dir)
          local path = vim.fs.normalize(vim.api.nvim_buf_get_name(bufnr))
          if vim.startswith(path, cue_store .. "/") then
            on_dir(cue_store)
          end
        end,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      local python = require("config.utils.python")

      vim.lsp.config.basedpyright = {
        capabilities = capabilities,
        flags = lsp_flags,
        root_markers = python.root_markers,
        before_init = function(_, config)
          local venv_python = python.venv_bin(config.root_dir, "python")
          if venv_python then
            config.settings = config.settings or {}
            config.settings.python = config.settings.python or {}
            config.settings.python.pythonPath = venv_python
          end
        end,
      }

      vim.lsp.config.ruff = {
        capabilities = capabilities,
        flags = lsp_flags,
        root_markers = python.root_markers,
        cmd = function(dispatchers, config)
          local ruff = python.venv_bin(config.root_dir, "ruff") or "ruff"
          return vim.lsp.rpc.start({ ruff, "server" }, dispatchers, {
            cwd = config.cmd_cwd or config.root_dir,
            env = config.cmd_env,
          })
        end,
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      }

      vim.lsp.config.cssls = {
        capabilities = require('cmp_nvim_lsp').default_capabilities(
          vim.lsp.protocol.make_client_capabilities()
        )
      }

      vim.lsp.config.elmls = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      -- vim.lsp.config.eslint = {
      --   on_attach = function(_, bufnr)
      --     vim.api.nvim_create_autocmd("BufWritePre", {
      --       buffer = bufnr,
      --       command = "LspEslintFixAll",
      --     })
      --   end,
      --   capabilities = capabilities,
      --   flags = lsp_flags,
      -- }

      vim.lsp.config.gopls = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      vim.lsp.config.lua_ls = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      vim.lsp.config.nushell = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      vim.lsp.config.nixd = {
        capabilities = capabilities,
        flags = lsp_flags,
        settings = {
          nixd = {
            nixpkgs = {
              expr = "import <nixpkgs> { }",
            },
            formatting = {
              command = { "nixpkgs-fmt" },
            },
          },
        }
      }

      vim.lsp.config.ruby_lsp = {
        capabilities = capabilities,
        flags = lsp_flags,
        init_options = {
          indexing = {
            excludedPatterns = {
              "**/.worktrees/**/*",
              "**/worktrees/**/*",
              "**/tmp/**/*",
              "**/vendor/**/*",
            },
          },
        },
      }

      vim.lsp.config.stimulus_ls = {
        offset_encoding = "utf-8",
      }

      vim.lsp.config.terraformls = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      vim.lsp.config.ts_ls = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      vim.lsp.config.taplo = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      vim.lsp.config.yamlls = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      if vim.fn.executable(vim.lsp.config.cue_lsp.cmd[1]) == 1 then
        vim.lsp.enable('cue_lsp')
      end
      vim.lsp.enable('basedpyright')
      vim.lsp.enable('eslint')
      vim.lsp.enable('gopls')
      vim.lsp.enable('lua_ls')
      vim.lsp.enable('nixd')
      vim.lsp.enable('nushell')
      vim.lsp.enable('ruby_lsp')
      vim.lsp.enable('ruff')
      vim.lsp.enable('stimulus_ls')
      vim.lsp.enable('taplo')
      vim.lsp.enable('terraformls')
      vim.lsp.enable('ts_ls')
    end,
  }
}
