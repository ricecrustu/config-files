return {
  "folke/trouble.nvim",
  cond = not vim.g.vscode,
  opts = {
    focus = true,
    multiline = false,
    win = { size = 0.3 },

    keys = {
      -- Toggle a vim-regex filter: type a pattern to apply, submit empty to
      -- clear. A fixed `id` means re-running replaces the previous pattern.
      ["<c-f>"] = {
        desc = "Filter by regex (empty clears)",
        action = require("utils.trouble").regex_filter,
      },
      -- Copy the dotted path of the item under the cursor, e.g. a.0.b.c
      ["<a-y>"] = {
        desc = "Copy symbol path",
        action = require("utils.trouble").copy_path,
      },
    },
  }, -- for default options, refer to the configuration section for custom setup.
  cmd = "Trouble",
  keys = {
    {
      "<leader>xX",
      "<cmd>Trouble diagnostics toggle<cr>",
      desc = "Trouble: Diagnostics",
    },
    {
      "<leader>xx",
      "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
      desc = "Trouble: Buffer Diagnostics",
    },
    {
      "<leader>fs",
      "<cmd>Trouble lsp_document_symbols toggle win.position=left pinned=true<cr>",
      desc = "Document Symbols (Trouble)",
    },
    {
      "<leader>fS",
      "<cmd>Trouble symbols toggle focus=false<cr>",
      desc = "Symbols (Trouble)",
    },
    {
      "<leader>fl",
      "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
      desc = "LSP Definitions / references / ... (Trouble)",
    },
    {
      "<leader>xL",
      "<cmd>Trouble loclist toggle<cr>",
      desc = "Location List (Trouble)",
    },
    {
      "<leader>xQ",
      "<cmd>Trouble qflist toggle<cr>",
      desc = "Quickfix List (Trouble)",
    },
  },
}
