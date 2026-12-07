local r = require("utils.remaps")

-- ──────────────────── local keybinds by file types ────────────────────
r.ftmap("lua", "n", "<localleader>x", ":.lua<CR>", "Run current line in Lua")
r.ftmap("lua", "v", "<localleader>x", ":.lua<CR>", "Run selection in Lua")
r.ftmap(
  "python",
  "n",
  "<localleader>x",
  require("utils.snacks").run_python_uv,
  "Run python script with uv"
)
r.ftmap(
  "python",
  "v",
  "<localleader>x",
  require("utils.snacks").run_python_uv,
  "Run selection with uv"
)
r.ftmap({ "lua", "python" }, "n", "<localleader>m", function()
  local module = require("utils.helpers").path_to_module()
  vim.fn.setreg("+", module)
  vim.notify("Copied module path: " .. module, vim.log.levels.INFO)
end, "Get current buffer module path")

r.noremap("n", "<localleader>s", "<cmd>source %<CR>", "Source the file")
r.noremap(
  "n",
  "<localleader>t",
  require("utils.snacks").toggle_run_term,
  "Toggle run terminal"
)
r.noremap("n", "<localleader>r", function()
  for name, _ in pairs(package.loaded) do
    if name:match("^config") or name:match("^plugins") then
      package.loaded[name] = nil
    end
  end
  dofile(vim.env.MYVIMRC)
  vim.notify("Reloaded Neovim config")
end, "Reload Neovim config")

-- new file
r.noremap("n", "<leader>fn", "<cmd>new<cr>", "New File")

-- Escape
r.noremap("i", "jk", "<esc>", "Escape Insert Mode")

-- Clear search, diff update and redraw
-- taken from runtime/lua/_editor.lua
r.noremap(
  "n",
  "<leader>ur",
  "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>",
  "Redraw / Clear hlsearch / Diff Update"
)

-- Resize window using <ctrl> arrow keys
r.noremap("n", "<C-Up>", "<cmd>resize +2<cr>", "Increase Window Height")
r.noremap("n", "<C-Down>", "<cmd>resize -2<cr>", "Decrease Window Height")
r.noremap(
  "n",
  "<C-Left>",
  "<cmd>vertical resize -2<cr>",
  "Decrease Window Width"
)
r.noremap(
  "n",
  "<C-Right>",
  "<cmd>vertical resize +2<cr>",
  "Increase Window Width"
)

-- buffers
r.noremap("n", "[b", "<cmd>bprevious<cr>", "Prev Buffer")
r.noremap("n", "]b", "<cmd>bnext<cr>", "Next Buffer")
r.noremap("n", "<leader>bb", "<cmd>e #<cr>", "Switch to Other Buffer")

-- windows
r.map("n", "<leader>-", "<C-W>s", "Split Window Below")
r.map("n", "<leader>|", "<C-W>v", "Split Window Right")
r.map("n", "<leader>wd", "<C-W>c", "Delete Window")

-- tabs
r.noremap("n", "<leader>tl", "<cmd>tablast<cr>", "Last Tab")
r.noremap("n", "<leader>td", "<cmd>tabclose<cr>", "Close Tab")
r.noremap("n", "<leader>to", "<cmd>tabonly<cr>", "Close Other Tabs")
r.noremap("n", "<leader>tf", "<cmd>tabfirst<cr>", "First Tab")
r.noremap("n", "<leader>tt", "<cmd>tabnew<cr>", "New Tab")
r.noremap("n", "<leader>tn", "<cmd>tabnext<cr>", "Next Tab")
r.noremap("n", "<leader>tp", "<cmd>tabprevious<cr>", "Previous Tab")

-- highlights under cursorLazyFile
r.noremap("n", "<leader>ui", vim.show_pos, "Inspect Pos")
r.noremap("n", "<leader>uI", function()
  vim.treesitter.inspect_tree()
  vim.api.nvim_input("I")
end, "Inspect Tree")

-- Copy absolute filepath to the clipboard
r.noremap("n", "<leader>f/", function()
  local filepath = vim.api.nvim_buf_get_name(0)
  vim.fn.setreg("+", filepath)
  vim.notify("Copied file path: " .. filepath, vim.log.levels.INFO)
end, "Copy absolute File Path to Clipboard")

-- Copy relative filepath to the clipboard
r.noremap("n", "<leader>f.", function()
  local filepath = vim.fn.fnamemodify(vim.fn.expand("%:~"), ":~:.")
  vim.fn.setreg("+", filepath)
  vim.notify("Copied file path: " .. filepath, vim.log.levels.INFO)
end, "Copy relative File Path to Clipboard")

-- location list
r.noremap("n", "<leader>xl", function()
  local success, err = pcall(
    vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose
      or vim.cmd.lopen
  )
  if not success and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, "Location List")

-- quickfix list
r.noremap("n", "<leader>xq", function()
  local success, err = pcall(
    vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose
      or vim.cmd.copen
  )
  if not success and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, "Quickfix List")

r.noremap("n", "[q", vim.cmd.cprev, "Previous Quickfix")
r.noremap("n", "]q", vim.cmd.cnext, "Next Quickfix")

-- diagnostic
local diagnostic_goto = function(next, severity)
  local go = next and vim.diagnostic.goto_next or vim.diagnostic.goto_prev
  severity = severity and vim.diagnostic.severity[severity] or nil
  return function()
    go({ severity = severity })
  end
end

r.noremap("n", "<leader>xd", vim.diagnostic.open_float, "Line Diagnostics")
r.noremap("n", "]d", diagnostic_goto(true), "Next Diagnostic")
r.noremap("n", "[d", diagnostic_goto(false), "Prev Diagnostic")
r.noremap("n", "]e", diagnostic_goto(true, "ERROR"), "Next Error")
r.noremap("n", "[e", diagnostic_goto(false, "ERROR"), "Prev Error")
r.noremap("n", "]w", diagnostic_goto(true, "WARN"), "Next Warning")
r.noremap("n", "[w", diagnostic_goto(false, "WARN"), "Prev Warning")

--keywordprg
r.noremap("n", "<leader>K", "<cmd>norm! K<cr>", "Keywordprg")

-- Add undo break-points
r.noremap("i", ",", ",<c-g>u")
r.noremap("i", ".", ".<c-g>u")
r.noremap("i", ";", ";<c-g>u")

-- quit
r.noremap("n", "<leader>q", "<cmd>q<cr>", "Quit")
r.noremap("n", "<leader>Q", "<cmd>qa<cr>", "Quit All")

-- Optional keymaps

-- Move Lines without mini.move
-- r.noremap("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", "Move Down" )
-- r.noremap("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", "Move Up" )
-- r.noremap("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", "Move Down" )
-- r.noremap("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", "Move Up" )
-- r.noremap("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", "Move Down" )
-- r.noremap("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", "Move Up" )

-- Move to window using the <ctrl> hjkl keys
-- r.map("n", "<C-h>", "<C-w>h", "Go to Left Window")
-- r.map("n", "<C-j>", "<C-w>j", "Go to Lower Window")
-- r.map("n", "<C-k>", "<C-w>k", "Go to Upper Window")
-- r.map("n", "<C-l>", "<C-w>l", "Go to Right Window")

-- r.noremap("n", "<leader>`", "<cmd>e #<cr>", "Switch to Other Buffer")
