local ut = require("utils.helpers")

-- ───────────────────── Sync with system clipboard ─────────────────────
vim.api.nvim_create_autocmd("UIEnter", {
  callback = function()
    vim.o.clipboard = vim.env.SSH_TTY and "" or "unnamedplus"
  end,
})

-- ───────────────────────── Disable ruff hover ─────────────────────────
vim.api.nvim_create_autocmd("LspAttach", {
  group = ut.augroup("lsp_attach_disable_ruff_hover"),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client == nil then
      return
    end
    if client.name == "ruff" then
      -- Disable hover in favor of Pyright/basedpyright
      client.server_capabilities.hoverProvider = false
    end
  end,
  desc = "LSP: Disable hover capability from Ruff",
})

-- ──────────────────────────── Reload file ─────────────────────────────
-- Check if we need to reload the file when it changed
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = ut.augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

-- ──────────────── go to last loc when opening a buffer ────────────────
vim.api.nvim_create_autocmd("BufReadPost", {
  group = ut.augroup("buf_last_loc"),
  callback = function(event)
    local exclude = { "gitcommit" }
    local buf = event.buf
    if
      vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].buf_last_loc
    then
      return
    end
    vim.b[buf].buf_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- ────────────────────────── Auto create dir ───────────────────────────
-- when saving a file, in case some intermediate directory does not exist
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  group = ut.augroup("auto_create_dir"),
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- ─────────────────── close some filetypes with <q> ────────────────────
vim.api.nvim_create_autocmd("FileType", {
  group = ut.augroup("close_with_q"),
  pattern = {
    "checkhealth",
    "dap-float",
    "dbout",
    "gitsigns-blame",
    "grug-far",
    "help",
    "lspinfo",
    "neotest-output",
    "neotest-output-panel",
    "neotest-summary",
    "notify",
    "qf",
    "spectre_panel",
    "startuptime",
    "tsplayground",
    "PlenaryTestPopup",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set("n", "q", function()
        vim.cmd("close")
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, {
        buffer = event.buf,
        silent = true,
        desc = "Quit buffer",
      })
    end)
  end,
})

-- ──────── make it easier to close man-files when opened inline ────────
vim.api.nvim_create_autocmd("FileType", {
  group = ut.augroup("man_unlisted"),
  pattern = { "man" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
  end,
})

-- ───────────── wrap and check for spell in text filetypes ─────────────
vim.api.nvim_create_autocmd("FileType", {
  group = ut.augroup("wrap_spell"),
  pattern = {
    "text",
    "tex",
    "typst",
    "gitcommit",
    "markdown",
    "json",
    "yaml",
    "toml",
  },
  callback = function()
    local wrap = { "text", "gitcommit", "json", "yaml", "toml" }
    local tw = { "typst", "markdown", "tex" }

    vim.opt_local.spell = true

    if vim.tbl_contains(wrap, vim.bo.filetype) then
      vim.opt_local.wrap = true
    end

    if vim.tbl_contains(tw, vim.bo.filetype) then
      vim.opt_local.textwidth = 80
    end
  end,
})

-- ────────────────── Fix conceallevel for json files ───────────────────
vim.api.nvim_create_autocmd({ "FileType" }, {
  group = ut.augroup("json_conceal"),
  pattern = { "json", "jsonl", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- ───────────── Disable signcolumn for specific filetypes ──────────────
vim.api.nvim_create_autocmd("FileType", {
  group = ut.augroup("disable_signcolumn"),
  pattern = ut.no_signcolumn_ft,
  callback = function()
    vim.opt_local.signcolumn = "no"
  end,
})

-- ────────────────── change tab settings by filetypes ──────────────────
vim.api.nvim_create_autocmd("FileType", {
  group = ut.augroup("two_indent"),
  pattern = { "markdown", "lua" },
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
  end,
})

-- ──────────────────────── set local spell file ────────────────────────
vim.api.nvim_create_autocmd({ "BufEnter", "OptionSet" }, {
  group = ut.augroup("spell_file"),
  callback = function(event)
    if vim.bo[event.buf].buftype == "" and vim.bo[event.buf].filetype ~= "" then
      local spell_dir = vim.fn.stdpath("config") .. "/spell"
      vim.fn.mkdir(spell_dir, "p")

      local lang = vim.split(vim.bo.spelllang, ",")[1]
      lang = lang:match("^[^_]+") or "en"

      vim.opt_local.spellfile = spell_dir
        .. "/"
        .. lang
        .. "."
        .. vim.o.encoding
        .. ".add"
    end
  end,
})

-- optional autocmds

-- resize splits if window got resized
-- vim.api.nvim_create_autocmd({ "VimResized" }, {
-- 	group = ut.augroup("resize_splits"),
-- 	callback = function()
-- 		local current_tab = vim.fn.tabpagenr()
-- 		vim.cmd("tabdo wincmd =")
-- 		vim.cmd("tabnext " .. current_tab)
-- 	end,
-- })

-- Highlight when yanking (copying) text.
-- Try it with `yap` in normal mode. See `:h vim.hl.on_yank()`
-- vim.api.nvim_create_autocmd("TextYankPost", {
-- 	desc = "Highlight when yanking (copying) text",
-- 	callback = function()
-- 		vim.hl.on_yank()
-- 	end,
-- })
