return {
  "folke/todo-comments.nvim",
  cond = not vim.g.vscode,
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
    keywords = {
      TODO = {
        icon = "󰄗 ",
        alt = { "[TODO]" },
      },
      IDEA = {
        icon = " ",
        color = "ok",
      },
      ASK = {
        icon = " ",
        alt = { "QUESTION", "Q", "ASK" },
      },
    },
    colors = {
      ok = { "DiagnosticOK", "#A6E3A1" },
    },
  },
  keys = {
    {
      "<Leader>ft",
      function()
        require("snacks").picker.todo_comments()
      end,
      desc = "Find Todo",
    },
    {
      "<Leader>fT",
      function()
        require("snacks").picker.todo_comments({
          keywords = { "TODO", "FIX", "FIXME" },
        })
      end,
      desc = "Find TODO/FIX/FIXME",
    },
  },
}
