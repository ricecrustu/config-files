local keymap = vim.keymap
local check_duplicates = require("utils.duplicates").check_duplicates
local ut = require("utils.helpers")

local M = {}

--- recursive mapping
--- @param mode string | table: keymap mode(s), e.g. "n" or {"n", "v"}
--- @param lhs string: keys to bind
--- @param rhs string | function: command or callback
--- @param desc string | nil: description
--- @param opts table | nil: additional vim options
function M.map(mode, lhs, rhs, desc, opts)
  local options = { remap = true, silent = true, desc = desc }
  if opts then
    options = vim.tbl_deep_extend("force", options, opts)
  end
  keymap.set(mode, lhs, rhs, options)
  check_duplicates(mode, lhs, desc)
end

--- Non-recursive mapping
--- @param mode string | table: keymap mode(s), e.g. "n" or {"n", "v"}
--- @param lhs string: keys to bind
--- @param rhs string | function: command or callback
--- @param desc string | nil: description
--- @param opts table | nil: additional vim options
function M.noremap(mode, lhs, rhs, desc, opts)
  local options = { remap = false, desc = desc }
  if opts then
    options = vim.tbl_deep_extend("force", options, opts)
  end
  M.map(mode, lhs, rhs, desc, options)
end

-- FileType specific mapping, default to Non-recursive mapping
--- @param ft string | table: file type(s), e.g. "lua" or {"lua", "python"}
--- @param mode string | table: keymap mode(s), e.g. "n" or {"n", "v"}
--- @param lhs string: keys to bind
--- @param rhs string | function: command or callback
--- @param desc string | nil: description
--- @param opts table | nil: additional vim options
function M.ftmap(ft, mode, lhs, rhs, desc, opts)
  local options = { remap = false, silent = true, desc = desc }
  if opts then
    options = vim.tbl_deep_extend("force", options, opts)
  end
  vim.api.nvim_create_autocmd("FileType", {
    pattern = ft,
    callback = function(args)
      opts = options
      opts.buffer = args.buf
      vim.keymap.set(mode, lhs, rhs, opts)
    end,
  })
end

-- - Register a virtual mapping or which-key hint
---@class WKAddOpts
---@field lhs string                             -- keys to bind / group prefix
---@field rhs? string|fun()                     -- command or callback (omit for groups)
---@field desc? string|fun():string             -- description (required when rhs is present)
---@field group? string|fun():string            -- group name (for virtual groups)
---@field mode? string|string[]                 -- e.g. "n", {"n","v"} (default "n")
---@field cond? boolean|fun():boolean           -- if falsey, skip registration
---@field hidden? boolean                       -- hide from which-key
---@field icon? string|fun():string             -- icon text
---@field proxy? string                         -- proxy to another mapping
function M.add_to_wk(opts)
  local ok, wk = pcall(require, "which-key")
  if not ok then
    return
  end

  -- guard & defaults
  if type(opts) ~= "table" then
    vim.notify("add_to_wk: expected table of named args", vim.log.levels.ERROR)
    return
  end
  if type(opts.lhs) ~= "string" then
    vim.notify("add_to_wk: 'lhs' (string) is required", vim.log.levels.ERROR)
    return
  end

  -- evaluate cond if provided
  if opts.cond ~= nil then
    local c = opts.cond
    local enabled = (type(c) == "function") and (pcall(c) and c() or false) or c
    if not enabled then
      return
    end
  end

  -- resolve any callable fields
  local function resolve(v)
    if type(v) == "function" then
      local okv, val = pcall(v)
      return okv and val or nil
    end
    return v
  end

  local desc = resolve(opts.desc)
  local group = resolve(opts.group)
  local icon = resolve(opts.icon)

  -- enforce desc for real mappings (rhs present)
  if opts.rhs ~= nil and (desc == nil or desc == "") then
    vim.notify(
      ("add_to_wk: 'desc' is required for mapping %q"):format(opts.lhs),
      vim.log.levels.WARN
    )
  end

  -- build which-key entry (array-style spec)
  local entry = { opts.lhs }
  if opts.rhs ~= nil then
    table.insert(entry, opts.rhs)
  end

  -- attach named fields directly; which-key understands these
  entry.desc = desc
  entry.group = group
  entry.mode = opts.mode or "n"
  entry.hidden = opts.hidden
  entry.icon = icon
  entry.proxy = opts.proxy

  -- pass a list of entries to wk.add
  wk.add({ entry })
end

--- @param keep_orig boolean | nil: additional vim options
--- @param regex boolean | nil: additional vim options
function M.replace_selection(keep_orig, regex)
  local mode = vim.fn.mode(true)
  local is_visual = ut.is_visual_mode(mode)
  local text = is_visual and ut.get_visual_selection(mode)
    or vim.fn.expand("<cword>")

  if text:sub(-1) == "$" then
    text = text:sub(1, -2) .. "\\" .. text:sub(-1)
  end
  if text:sub(1, 1) == "^" then
    text = "\\" .. text
  end

  local escape_chars = regex and "[{(<.*+~?%&@=/\\>)}]" or "[.*/\\~]"
  local escaped = vim.fn.escape(text, escape_chars)

  local replacement = ""
  if keep_orig then
    if regex then
      escaped = "(" .. escaped .. ")"
      replacement = "\\1"
    else
      replacement = escaped
    end
  end

  local cmd_pre = is_visual and ":<C-u>" or ":"
  local cmd_start = regex and "%s/\\v" or "%s/"
  local cmd = cmd_pre .. cmd_start .. escaped .. "/" .. replacement .. "/gcI"

  local keys = vim.api.nvim_replace_termcodes(
    cmd .. "<Left><Left><Left><Left>",
    true,
    false,
    true
  )

  vim.api.nvim_feedkeys(keys, "n", false)
end

function M.replace_in_visual() end

return M
