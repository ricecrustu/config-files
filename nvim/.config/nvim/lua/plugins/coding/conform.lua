return {
  "stevearc/conform.nvim",
  cond = not vim.g.vscode,
  event = { "BufReadPre", "BufNewFile", "BufWritePre" },
  cmd = { "ConformInfo" },
  dependencies = { "mason.nvim" },
  keys = {
    {
      "<leader>cf",
      function()
        require("conform").format({ async = true }, function(err, did_edit)
          if not err and did_edit then
            vim.notify(
              "Code formatted",
              vim.log.levels.INFO,
              { title = "Conform" }
            )
          end
        end)
      end,
      mode = { "n", "v" },
      desc = "Format buffer",
    },
    {
      "<leader>cF",
      function()
        require("conform").format({
          formatters = { "injected" },
          timeout_ms = 3000,
        })
      end,
      mode = { "n", "v" },
      desc = "Format Injected Languages",
    },
  },
  opts = {
    default_format_opts = { lsp_format = "fallback" },
    formatters_by_ft = {
      -- ───────────────────────────── main ─────────────────────────────
      sh = { "shfmt" },
      zsh = { "shfmt" },
      bash = { "shfmt" },
      toml = { "tombi" },
      yaml = { "prettierd" },
      json = { "prettierd" },
      jsonc = { "prettierd" },
      tex = { "latexindent" },
      markdown = { "prettierd" },
      python = { "docformatter", "ruff_organize_imports", "ruff_format" },
      -- ──────────────────────────── other ─────────────────────────────
      c = { "clang-format" },
      lua = { "stylua" },
      css = { "prettierd" },
      html = { "prettierd" },
      javascript = { "prettierd" },
      bigfile = { "prettierd" },
      -- Use the "_" filetype to run formatters on filetypes that don't have other formatters configured.
      ["_"] = { "trim_whitespace" },
      -- Use the "*" filetype to run formatters on all filetypes.
      -- ["*"] = { "codespell" },
    },
    format_on_save = function(bufnr)
      -- Disable with a global or buffer-local variable
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return
      end
      return { timeout_ms = 3000, lsp_format = "fallback" }
    end,
    formatters = {
      injected = {
        options = { ignore_errors = false },
        -- Map of treesitter language to filetype
        lang_to_ft = {
          bash = "sh",
        },
        -- Map of treesitter language to file extension
        -- A temporary file name with this extension will be generated during formatting
        -- because some formatters care about the filename.
        lang_to_ext = {
          bash = "sh",
          c_sharp = "cs",
          c = "c",
          elixir = "exs",
          javascript = "js",
          julia = "jl",
          latex = "tex",
          markdown = "md",
          python = "py",
          ruby = "rb",
          rust = "rs",
          teal = "tl",
          typescript = "ts",
        },
      },
      shfmt = {
        append_args = { "-i", "4" },
      },
      docformatter = {
        command = "docformatter",
        args = { "-" },
        stdin = true,
      },
      prettierd = {
        env = {
          PRETTIERD_DEFAULT_CONFIG = vim.fn.expand(
            "~/.config/nvim/utils/linter-config/.prettierrc.toml"
          ),
        },
      },
      stylua = {
        append_args = {
          "--config-path",
          vim.fn.expand("~/.config/nvim/utils/linter-config/.stylua.toml"),
        },
      },
      ["clang-format"] = {
        append_args = {
          '--style="{BasedOnStyle: LLVM, IndentWidth: 4, ContinuationIndentWidth: 4, TabWidth: 4, UseTab: Never}"',
        },
      },
      latexindent = {
        append_args = {
          "-m",
          "-rv",
          "-l="
            .. vim.fn.expand(
              "~/.config/nvim/utils/linter-config/latex_indent.yaml"
            ),
        },
      },
    },
  },
  init = function()
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
  end,
}
