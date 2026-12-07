return {
  "danymat/neogen",
  cond = not vim.g.vscode,
  -- Uncomment next line if you want to follow only stable versions
  -- version = "*"
  keys = {
    {
      "<leader>cd",
      function()
        require("neogen").generate()
      end,
      mode = { "n" },
      desc = "Generate docstrings",
    },
  },
  opts = {
    snippet_engine = "luasnip",
    languages = {
      python = {
        template = { annotation_convention = "google_docstrings" },
      },
    },
  },
}
