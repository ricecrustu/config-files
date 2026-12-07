return {
  {
    "mason-org/mason.nvim",
    event = "VeryLazy",
    opts = {
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
      -- Formatters/linters only. LSPs → mason-lspconfig, DAP → mason-nvim-dap.
      ensure_installed = {
        "shfmt",
        "stylua",
        "prettierd",
        "latexindent",
        "docformatter",
        "clang-format",
      },
    },
    config = function(_, opts)
      require("mason").setup(opts)
      local mr = require("mason-registry")
      mr.refresh(function()
        for _, name in ipairs(opts.ensure_installed) do
          local ok, pkg = pcall(mr.get_package, name)
          if not ok then
            vim.notify(
              ("mason: unknown package %q"):format(name),
              vim.log.levels.WARN
            )
          elseif not pkg:is_installed() then
            pkg:install()
          end
        end
      end)
    end,
  },
}
