return {
  "folke/which-key.nvim",
  cond = not vim.g.vscode,
  event = "VeryLazy",
  init = function()
    vim.o.timeout = true
    vim.o.timeoutlen = 500
  end,
  opts = {
    preset = "modern",
    delay = 500,
    spec = {
      { "<leader>a", group = "AI tools", mode = { "x", "n" } },
      { "<leader>b", group = "Buffer" },
      { "<leader>c", group = "Code", mode = { "x", "n" } },
      { "<leader>f", group = "Find/File" },
      { "<leader>g", group = "Git", mode = { "x", "n" } },
      { "<leader>s", group = "Search", mode = { "x", "n" } },
      { "<leader>t", group = "Toggle" },
      { "<leader>u", group = "UI" },
      { "<leader>w", group = "Window" },
      { "<leader>d", group = "Debug", mode = { "x", "n" } },
      { "<leader>dt", group = "Debug Focus on" },
      { "<leader>p", group = "Pick", icon = "󱈄" },
      { "<leader>x", group = "List", icon = "󰉻" },
      {
        "<leader>r",
        group = "Replace/Reveal",
        icon = "󰬳",
        mode = { "x", "n" },
      },
    },
  },
}
