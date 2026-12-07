return {
  { "nvim-lua/plenary.nvim", cond = not vim.g.vscode },
  {
    "fei6409/log-highlight.nvim",
    cond = not vim.g.vscode,
    ft = "log",
    opts = {},
  },
  {
    "christoomey/vim-tmux-navigator",
    -- lazy = false,
    cond = not vim.g.vscode,
    init = function()
      vim.g.tmux_navigator_no_mappings = 1
    end,
    config = function()
      dofile(
        vim.fn.expand(
          "~/.config/herdr/plugins/config/vim-herdr-navigation/nvim.lua"
        )
      )
    end,
  },
}
