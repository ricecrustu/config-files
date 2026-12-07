local M = {}

--          ╭─────────────────────────────────────────────────────────╮
--          │                  MiniOperators helpers                  │
--          ╰─────────────────────────────────────────────────────────╯
local function compare(a, b)
  local a_lower = a:lower()
  local b_lower = b:lower()

  local a_is_lower = a == a_lower
  local b_is_lower = b == b_lower

  -- lowercase-only items first
  if a_is_lower ~= b_is_lower then
    return a_is_lower
  end

  -- case-insensitive alphabetical order
  if a_lower ~= b_lower then
    return a_lower < b_lower
  end

  -- deterministic fallback
  return a < b
end

function M.sort_func(content)
  local opts = {}
  opts.compare_fun = compare

  if content.submode == "v" then
    local delimiter = vim.fn.input("Sort delimiter: ")
    if delimiter ~= "" then
      opts.split_patterns = { "%s*" .. vim.pesc(delimiter) .. "%s*" }
    end
  end

  return MiniOperators.default_sort_func(content, opts)
end

--          ╭─────────────────────────────────────────────────────────╮
--          │                  MiniSessions helpers                   │
--          ╰─────────────────────────────────────────────────────────╯

function M.global_session_name(cwd)
  local cwd = cwd or vim.fn.getcwd()
  local sname = cwd:match("([^/]+)$")
  return sname .. ".vim"
end

function M.is_session(session_name)
  local session_name = session_name or M.global_session_name()
  local global_session = MiniSessions.detected[session_name]
  local local_session = MiniSessions.detected["Session.vim"]
  return global_session or local_session
end

function M.auto_read()
  -- This autocmd is registered before lazy.nvim, so defer until all
  -- VeryLazy plugin handlers, including mini.sessions setup, finish.
  vim.schedule(function()
    -- Do not replace a file explicitly passed to Neovim.
    if vim.fn.argc() > 0 then
      return
    end

    local session = M.is_session()
    if session then
      MiniSessions.read(session.name)
    end
  end)
end

--          ╭─────────────────────────────────────────────────────────╮
--          │                    MiniFiles helpers                    │
--          ╰─────────────────────────────────────────────────────────╯

local function is_ignored_ft(ft)
  local is_ignored = false
  for _, ftype in ipairs(require("utils.helpers").lualine_ignored_ft) do
    if ftype == ft then
      is_ignored = true
      return is_ignored
    end
  end
  return is_ignored
end

local function get_filetype_by_window_id(winid)
  local bufnr = vim.api.nvim_win_get_buf(winid)
  if bufnr then
    return vim.bo[bufnr].filetype
  else
    print("no valid bufnr found")
    return nil
  end
end

local function get_other_win_id(cur_win)
  local window_ids = vim.api.nvim_list_wins()
  for _, win_id in ipairs(window_ids) do
    if win_id ~= cur_win then
      local ft = get_filetype_by_window_id(win_id)
      if not is_ignored_ft(ft) then
        return win_id
      end
    end
  end
end

local function get_entry()
  local entry = MiniFiles.get_fs_entry() or {}
  if entry.path == nil then
    return vim.notify("Cursor is not on valid entry")
  end
  return entry
end

-- Open path with system default handler (useful for non-text files)
function M.ui_open()
  local path = get_entry().path
  vim.ui.open(path)
end

-- Set focused directory as current working directory
function M.set_cwd()
  local path = get_entry().path
  vim.fn.chdir(vim.fs.dirname(path))
end

-- Yank in register full path of entry under cursor
function M.yank_full_path()
  local filepath = get_entry().path
  vim.fn.setreg(vim.v.register, filepath)
  vim.notify("Copied file path: " .. filepath, vim.log.levels.INFO)
end

-- Yank in register relative path (to cwd) of entry under cursor
function M.yank_relative_path()
  local path = get_entry().path
  local filepath = vim.fn.fnamemodify(path, ":~:.")
  vim.fn.setreg(vim.v.register, filepath)
  vim.notify("Copied file path: " .. filepath, vim.log.levels.INFO)
end

function M.grep_in_dir()
  local entry = get_entry()
  if entry.fs_type ~= "directory" then
    return
  end
  MiniFiles.close()
  Snacks.picker.grep({ dirs = { entry.path } })
end

local function filter_show(fs_entry)
  return true
end

local show_dot = true

local function filter_dotfiles(fs_entry)
  return not vim.startswith(fs_entry.name, ".")
end

function M.toggle_dotfile()
  show_dot = not show_dot
  local new_filter = show_dot and filter_show or filter_dotfiles
  MiniFiles.refresh({ content = { filter = new_filter } })
end

local show_pycache = true

local function filter_pycache(fs_entry)
  return not vim.startswith(fs_entry.name, "__pycache__")
end

function M.toggle_pycache()
  show_pycache = not show_pycache
  local new_filter = show_pycache and filter_show or filter_pycache
  MiniFiles.refresh({ content = { filter = new_filter } })
end

function M.mini_map_split(buf_id, lhs, direction)
  local rhs = function()
    -- Make new window and set it as target
    local cur_target = MiniFiles.get_explorer_state().target_window
    local new_target = nil

    if direction == "other" then
      new_target = get_other_win_id(cur_target)
    else
      new_target = vim.api.nvim_win_call(cur_target, function()
        vim.cmd(direction .. " split")
        return vim.api.nvim_get_current_win()
      end)
    end
    -- print("cur_target" .. cur_target .. ", new_target" .. new_target)

    MiniFiles.set_target_window(new_target)
    MiniFiles.go_in()
  end

  -- Adding `desc` will result into `show_help` entries
  local desc = "Split " .. direction
  vim.keymap.set("n", lhs, rhs, { buffer = buf_id, desc = desc })
end

local function set_mark(id, path, desc)
  if type(path) == "function" then
    MiniFiles.set_bookmark(id, path, { desc = desc })
  else
    path = vim.fn.fnamemodify(path, ":p")
    if vim.fn.isdirectory(path) == 1 then
      MiniFiles.set_bookmark(id, path, { desc = desc })
    end
  end
end

local function get_project_root(cwd, session_name)
  local src = cwd .. "/src/" .. session_name
  if vim.fn.isdirectory(src) == 1 then
    return src
  end
  return cwd
end

function M.auto_bookmarks()
  local bm = require("utils.bookmarks")
  local cwd = vim.fn.getcwd()
  local sn = M.global_session_name(cwd):lower():gsub(".vim$", "")
  if bm[sn] then
    -- set bookmarks for the project root
    local proot = get_project_root(cwd, sn)
    set_mark(".", proot, "Project root")
    if cwd ~= proot then
      set_mark("~", cwd, "Project cwd")
    end
    -- set bookmarks for each item
    for id, item in pairs(bm[sn]) do
      local path = item.path or item[1]
      local desc = item.desc or item[2] or id

      if not vim.startswith(path, "/") then
        path = cwd .. "/" .. path
      end

      set_mark(id, path, desc)
    end
  end
end

function M.ai_buffer(ai_type)
  local start_line, end_line = 1, vim.fn.line("$")
  if ai_type == "i" then
    -- Skip first and last blank lines for `i` textobject
    local first_nonblank, last_nonblank =
      vim.fn.nextnonblank(start_line), vim.fn.prevnonblank(end_line)
    -- Do nothing for buffer with all blanks
    if first_nonblank == 0 or last_nonblank == 0 then
      return { from = { line = start_line, col = 1 } }
    end
    start_line, end_line = first_nonblank, last_nonblank
  end

  local to_col = math.max(vim.fn.getline(end_line):len(), 1)
  return {
    from = { line = start_line, col = 1 },
    to = { line = end_line, col = to_col },
  }
end

return M
