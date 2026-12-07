return {
  dir = "~/.config/nvim/local_plugins/focus.nvim",
  cond = not vim.g.vscode,
  event = "VeryLazy",
  config = function()
    local ignore_filetypes = require("utils.helpers").focus_ignored_ft
    local ignore_buftypes = { "popup", "quickfix", "nofile" } -- "nofile", "prompt"

    require("focus").setup({
      enable = true, -- Enable module
      commands = true, -- Create Focus commands
      autoresize = {
        enable = true, -- Enable or disable auto-resizing of splits
        minwidth = 8, -- Force minimum width for the unfocused window
        focusedwindow_minwidth = 80, --Force minimum width for the focused window
        ignored_buftype = ignore_buftypes,
        ignored_filetype = ignore_filetypes,
      },
    })

    local r = require("utils.remaps")
    r.noremap("n", "<C-w>t", "<cmd>FocusToggle<cr>", "Toggle on Focus globally")
    r.noremap("n", "<C-w>a", "<cmd>FocusAutoresize<cr>", "Focus: Auto Resize")
    r.noremap("n", "<C-w>m", "<cmd>FocusMaximise<cr>", "Focus: Maximise Window")
    r.noremap(
      "n",
      "<C-w>e",
      "<cmd>FocusEqualise<cr>",
      "Focus: Equalize  Window"
    )
  end,
}
