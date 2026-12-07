return {
  "folke/noice.nvim",
  cond = not vim.g.vscode,
  event = "VeryLazy",
  dependencies = {
    "MunifTanjim/nui.nvim",
    "rcarriga/nvim-notify",
  },
  opts = {
    presets = {
      long_message_to_split = true, -- long messages will be sent to a split
      lsp_doc_border = true,
    },
    messages = {
      view_search = false,
    },
    lsp = {
      hover = { enabled = true, silent = true },
      signature = { enabled = true },
    },
    routes = {
      {
        filter = {
          event = "msg_show",
          kind = "",
          find = "written",
        },
        opts = { skip = true },
      },
      {
        filter = {
          event = "lsp",
          kind = "progress",
          cond = function(message)
            local client = vim.tbl_get(message.opts, "progress", "client")
            local mode = vim.api.nvim_get_mode().mode:sub(1, 1)
            return client == "basedpyright"
          end,
        },
        opts = { skip = true },
      },
    },
  },
}
