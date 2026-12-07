return {
  "MeanderingProgrammer/render-markdown.nvim",
  cond = not vim.g.vscode,
  enabled = true,
  ft = { "markdown", "quarto" },
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" }, -- if you use the mini.nvim suite
  opts = {
    completions = { lsp = { enabled = true } },
    latex = { enabled = true },
    dash = { icon = "─ " },
    bullet = { icons = { "⚫", "⚪", "", "" } },
    checkbox = {
      right_pad = 0,
      checked = { scope_highlight = "@markup.strikethrough" },
      custom = {
        pending = { raw = "[/]", rendered = "󱎖 ", highlight = "Keyword" },
        canceled = { raw = "[~]", rendered = "󰍶 ", highlight = "Number" },
      },
    },
    pipe_table = {
      cell = "trimmed",
    },
    code = {
      sign = false,
      width = "block",
      min_width = 80,
      position = "right",
      border = "thick",
      left_pad = 2,
      right_pad = 4,
      language_pad = 1,
    },
    heading = {
      position = "inline",
      signs = { "󰫎", "", "", "", "", "" },
      icons = { "󰼏 ", "󰎨 ", "󰼑 ", "󰎲 ", "󰼓 ", "󰎴 " },
      width = { "full", "block", "block", "block", "block", "block" },
    },
    link = {
      wiki = {
        icon = "",
        body = function(ctx)
          local dest
          local icon = "󱗖 "
          if vim.startswith(ctx.destination, "#") then
            icon = "󱅿 "
            dest = ctx.alias or ctx.destination:sub(2)
          else
            dest = ctx.alias or ctx.destination
          end
          return icon .. dest
        end,
      },
      custom = {
        python = { pattern = "%.py$", icon = "󰌠 " },
        json = { pattern = "%.json$", icon = " " },
      },
    },
  },
}
