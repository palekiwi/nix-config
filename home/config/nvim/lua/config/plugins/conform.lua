-- conform.nvim: async formatting runner. Step one of the null-ls -> conform
-- migration (null-ls is archived/unmaintained). Markdown and Python for now;
-- other filetypes keep formatting through null-ls until they are moved over.
-- mdformat resolves from the Nix PATH (programs.neovim.extraPackages); ruff
-- prefers the project's .venv and falls back to the Nix PATH.
return {
  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = function()
      local python = require("config.utils.python")
      local ruff = {
        command = function(_, ctx)
          return python.bin_for_buf(ctx.buf, "ruff")
        end,
      }
      return {
        formatters_by_ft = {
          markdown = { "mdformat" },
          python = { "ruff_organize_imports", "ruff_format" },
        },
        formatters = {
          ruff_format = ruff,
          ruff_organize_imports = ruff,
        },
        -- mdformat defaults to --wrap=keep: it normalizes structure (blank
        -- lines around headings/lists, list markers, trailing whitespace)
        -- without reflowing prose -- wrapping stays the job of the `gw`
        -- operator in ftplugin/markdown/init.lua. Format-on-save stays off
        -- here; non-markdown filetypes keep the null-ls save hook.
        format_on_save = false,
      }
    end,
  },
}
