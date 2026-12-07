local M = {}

--          ╭─────────────────────────────────────────────────────────╮
--          │                General treesitter types                 │
--          ╰─────────────────────────────────────────────────────────╯
M.CONTAINER_KINDS = {
  Module = true,
  Object = true,
  Array = true,
  Package = true,
  Namespace = true,
  Class = true,
  Struct = true,
  Interface = true,
  Enum = true,
}

--          ╭─────────────────────────────────────────────────────────╮
--          │              General filetype definitions               │
--          ╰─────────────────────────────────────────────────────────╯
local ignored_ft = {
  "trouble",
  "dap-repl",
  "dap-terminal",
  "dapui_console",
  "dapui_watches",
  "dap-view-term",
  "dap-view-hover",
  "sidekick_terminal",
  "snacks_picker_list",
}

local lualine_specific_ft = {
  "noice",
  "snacks_terminal",
  "snacks_dashboard",
  "snacks_picker_input",
}

local focus_specific_ft = {}

M.lualine_nofocus =
  { "dap-view", "dapui_scopes", "dapui_stacks", "dapui_breakpoints" }

M.lualine_ignored_ft =
  vim.iter({ ignored_ft, lualine_specific_ft }):flatten():totable()

M.focus_ignored_ft = vim
  .iter({ ignored_ft, focus_specific_ft, M.lualine_nofocus })
  :flatten()
  :totable()

M.no_signcolumn_ft = vim
  .iter({ ignored_ft, lualine_specific_ft, focus_specific_ft })
  :flatten()
  :totable()

--          ╭─────────────────────────────────────────────────────────╮
--          │                General helpful functions                │
--          ╰─────────────────────────────────────────────────────────╯

-- ─────────────────────────── create augroup ───────────────────────────
---Creates an augroup while clearing previous autocmds
---@param name string The name of the augroup
---@return number augroup_id The augroup id
function M.augroup(name)
  return vim.api.nvim_create_augroup(name, { clear = true })
end

-- ──────────────────── check if the buf is visible ─────────────────────
function M.is_buf_visible(bufnr)
  local visible = #vim.fn.win_findbuf(bufnr) > 0
  return visible
end

function M.buf_not_visible(bufnr)
  return #vim.fn.win_findbuf(bufnr) <= 0
end

-- ───────────────────── get visual mode selection ──────────────────────
function M.get_visual_selection(vim_mode)
  local start_pos = vim.fn.getpos("v")
  local end_pos = vim.fn.getpos(".")
  local mode = vim_mode or vim.fn.mode()

  return table.concat(
    vim.fn.getregion(start_pos, end_pos, { type = mode }),
    "\n"
  )
end

function M.is_visual_mode(vim_mode)
  local mode = vim_mode or vim.fn.mode(true)
  local is_visual = mode == "v" or mode == "V" or mode == "\22"
  return is_visual
end

-- ──────────────────── get line text in the buffer ─────────────────────
---@param bufnr? integer
---@param start_idx? integer
---@param end_idx? integer
---@return string
function M.get_buf_lines(bufnr, start_idx, end_idx)
  bufnr = bufnr or 0
  start_idx = start_idx or 0
  end_idx = end_idx or -1

  local lines = vim.api.nvim_buf_get_lines(bufnr, start_idx, end_idx, false)

  return table.concat(lines, "\n")
end

-- ─────────────────────────── confirm popup ────────────────────────────
function M.confirm_then(message)
  if vim.fn.confirm(message, "&Yes\n&No", 2) == 1 then
    return true
  end
end

-- ────────────────── convert file path to module path ──────────────────
local languages = {
  python = {
    extension = "%.py$",
    init = "__init__",
  },
  lua = {
    extension = "%.lua$",
    init = "init",
    prefix = "^lua/",
  },
}
local function current_module(filetype, path)
  local root

  if filetype == "lua" then
    -- Everything after the nearest lua/ directory is the module path.
    root = path:match("^(.*)/lua/")
    assert(root, "Lua file is not inside a lua/ directory")
  else
    -- Find the Python project root.
    root = vim.fs.root(path, {
      "pyproject.toml",
      "setup.py",
      "setup.cfg",
      ".git",
    }) or vim.fn.getcwd()

    -- Support the common src/package/module.py project layout.
    local src = vim.fs.joinpath(root, "src")
    if path:sub(1, #src + 1) == src .. "/" then
      root = src
    end
  end

  local relative = vim.fs.relpath(root, path)
  assert(relative, "current file is not inside the project root")

  return relative
end

function M.path_to_module(path, filetype)
  filetype = filetype or vim.bo.filetype
  path = path or vim.fs.normalize(vim.api.nvim_buf_get_name(0))

  assert(path ~= "", "current buffer has no file")
  local config = assert(languages[filetype], "unsupported language")

  local module = current_module(filetype, path)
  module = module:gsub("\\", "/"):gsub("^%./", "")

  if config.prefix then
    module = module:gsub(config.prefix, "")
  end

  assert(module:match(config.extension), "unexpected file extension")
  module = module
    :gsub(config.extension, "")
    :gsub("/" .. config.init .. "$", "")
    :gsub("/", ".")

  return module
end

return M
