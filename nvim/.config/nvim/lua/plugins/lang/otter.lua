return {
  {
    "jmbuhr/otter.nvim",
    enabled = true,
    lazy = true,
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    keys = {
      {
        "<leader>co",
        function()
          local bufnr = vim.api.nvim_get_current_buf()

          if vim.bo[bufnr].filetype ~= "markdown" then
            vim.notify("🦦 is only enabled for Markdown", vim.log.levels.WARN)
            return
          end

          local otter = require("otter")
          local client_name = ("otter-ls[%d]"):format(bufnr)
          local active = false

          for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
            if client.name == client_name then
              active = true
              break
            end
          end

          if active then
            otter.deactivate()
            vim.notify("🦦 support disabled")
            return
          end

          otter.activate(
            {
              "python",
              "bash",
              "yaml",
              "toml",
              "json",
            },
            true, -- Enable completion
            true -- Enable diagnostics
          )

          vim.notify("🦦 support enabled")
        end,
        mode = "n",
        desc = "Toggle otter injected-language support",
      },
    },

    opts = {
      lsp = {
        -- Update after saving or leaving insert mode.
        diagnostic_update_events = {
          "BufWritePost",
          "InsertLeave",
        },
      },

      -- TOML is not in Otter's current default extension table.
      extensions = {
        toml = "toml",
      },
    },
  },
}
