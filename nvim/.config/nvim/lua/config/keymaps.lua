local r = require("utils.remaps")

vim.keymap.set("n", " ", "<nop>", { silent = true })
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- better up/down
r.noremap(
  { "n", "x" },
  "j",
  "v:count == 0 ? 'gj' : 'j'",
  "Down",
  { expr = true }
)
r.noremap({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", "Up", { expr = true })

r.noremap("n", "<C-e>", "5<C-e>", "Scroll down 5 lines")
r.noremap("n", "<C-y>", "5<C-y>", "Scroll up 5 lines")

-- better left/right
r.noremap({ "n", "v", "o" }, "<S-h>", "^", "Start of Line")
r.noremap({ "n", "v", "o" }, "<S-l>", "$", "End of Line")

-- Clear search and stop snippet on escape
r.noremap({ "i", "n", "s" }, "<esc>", function()
  vim.cmd("noh")
  return "<esc>"
end, "Escape and Clear hlsearch", { expr = true })

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
r.noremap(
  "n",
  "n",
  "'Nn'[v:searchforward].'zv'",
  "Next Search Result",
  { expr = true }
)
r.noremap(
  "x",
  "n",
  "'Nn'[v:searchforward]",
  "Next Search Result",
  { expr = true }
)
r.noremap(
  "o",
  "n",
  "'Nn'[v:searchforward]",
  "Next Search Result",
  { expr = true }
)
r.noremap(
  "n",
  "N",
  "'nN'[v:searchforward].'zv'",
  "Prev Search Result",
  { expr = true }
)
r.noremap(
  "x",
  "N",
  "'nN'[v:searchforward]",
  "Prev Search Result",
  { expr = true }
)
r.noremap(
  "o",
  "N",
  "'nN'[v:searchforward]",
  "Prev Search Result",
  { expr = true }
)

-- Select the last pasted
r.noremap("n", "gy", "`[v`]", "Select last paste/yank")
-- Delete characters without copying to the clipboard
r.noremap("n", "x", '"_x', "Delete character without copying to clipboard")

-- Replace word under cursor/ selected text globally
r.noremap({ "n", "x" }, "<leader>rw", function()
  r.replace_selection(true)
end, "Replace text globally (pre-filled)", { silent = false })
r.noremap({ "n", "x" }, "<leader>rW", function()
  r.replace_selection()
end, "Replace text globally", { silent = false })
r.noremap({ "n", "x" }, "<leader>rr", function()
  r.replace_selection(true, true)
end, "Replace text globally (pre-filled, regex)", { silent = false })
r.noremap({ "n", "x" }, "<leader>rR", function()
  r.replace_selection(false, true)
end, "Replace text globally (regex)", { silent = false })
r.noremap(
  { "v" },
  "<leader>rs",
  [[:s/\%V//gcI<Left><Left><Left><Left><Left>]],
  "Replace within selection",
  { silent = false }
)
-- copy and comment out the current line then paste it below
r.map(
  "n",
  "yc",
  "yygccp",
  "Copy and Comment Out Current Line then paste it below"
)

-- File
r.noremap({ "n", "v" }, "<C-s>", "<cmd>w<cr><esc>", "Save File")
r.noremap("n", "<Leader>fP", function()
  vim.cmd("normal! ggVGp")
end, "Paste clipboard to file (replace all)")

-- better indenting
r.noremap("v", "<", "<gv", "Unindent")
r.noremap("v", ">", ">gv", "Indent")

-- commenting
r.noremap(
  "n",
  "gco",
  "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>",
  "Add Comment Below"
)
r.noremap(
  "n",
  "gcO",
  "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>",
  "Add Comment Above"
)

if vim.g.vscode then
  -- VSCode Neovim
  require("config.keymaps_vscode")
else
  -- ordinary Neovim
  require("config.keymaps_neovim")
  require("config.commands")
end
