local utils = require("focus.utils")
local layout = require("focus.layout")
local M = {}

-- Moved before save_fixed_win_dims so it can be reused there
local function is_normal_window(winid)
  if not vim.api.nvim_win_is_valid(winid) then
    return false
  end

  return vim.api.nvim_win_get_config(winid).relative == ""
end

local function usable_editor_height()
  local height = vim.o.lines - vim.o.cmdheight

  if vim.o.laststatus ~= 0 then
    height = height - 1
  end

  if vim.o.showtabline == 2 then
    height = height - 1
  elseif vim.o.showtabline == 1 and #vim.api.nvim_list_tabpages() > 1 then
    height = height - 1
  end

  return math.max(height, 1)
end

-- Returns true if the window's buftype or filetype appears in the ignore lists
local function is_ignored(config, winid)
  local buf = vim.api.nvim_win_get_buf(winid)
  return vim.tbl_contains(config.ignored_buftype, vim.bo[buf].buftype)
    or vim.tbl_contains(config.ignored_filetype, vim.bo[buf].filetype)
end

-- Windows autoresize must never touch: explicitly disabled via focus_disable, or
-- in the ignore lists. Used both to snapshot dims and to skip them while resizing,
-- so we never call nvim_win_set_width/height on them -- important for terminals
-- (sidekick, dap-view-term) where an explicit resize forces a PTY reflow/redraw.
local function is_fixed_win(config, winid)
  local buf = vim.api.nvim_win_get_buf(winid)
  return vim.w[winid].focus_disable
    or vim.b[buf].focus_disable
    or (config and is_ignored(config, winid))
    or false
end

-- Returns the matching fixed entry for a window, or nil.
-- name is matched against buftype, filetype, and the trailing portion of bufname.
local function get_fixed_entry(config, winid)
  if #config.fixed == 0 then
    return nil
  end
  local buf = vim.api.nvim_win_get_buf(winid)
  local buftype = vim.bo[buf].buftype
  local filetype = vim.bo[buf].filetype
  local bufname = vim.api.nvim_buf_get_name(buf)
  for _, entry in ipairs(config.fixed) do
    if
      entry.name == buftype
      or entry.name == filetype
      or vim.endswith(bufname, entry.name)
    then
      return entry
    end
  end
  return nil
end

-- Saves current dims of windows that must not be touched by autoresize:
-- those with focus_disable set, and those matching ignored_buftype/filetype.
-- Fixed-size windows are handled separately by apply_fixed_wins.
local function save_fixed_win_dims(config)
  local saved = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_normal_window(win) and is_fixed_win(config, win) then
      saved[win] = {
        width = vim.api.nvim_win_get_width(win),
        height = vim.api.nvim_win_get_height(win),
      }
    end
  end
  return saved
end

local function restore_fixed_win_dims(saved)
  for win, dims in pairs(saved) do
    if vim.api.nvim_win_is_valid(win) then
      -- Only set when the value actually changed: re-applying a terminal
      -- window's size forces a needless PTY reflow that garbles TUI programs.
      if vim.api.nvim_win_get_width(win) ~= dims.width then
        vim.api.nvim_win_set_width(win, dims.width)
      end
      if vim.api.nvim_win_get_height(win) ~= dims.height then
        vim.api.nvim_win_set_height(win, dims.height)
      end
    end
  end
end

-- After normal autoresize, override any window that matches a fixed entry.
local function apply_fixed_wins(config)
  if #config.fixed == 0 then
    return
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_normal_window(win) then
      local entry = get_fixed_entry(config, win)
      if entry then
        if type(entry.width) == "number" then
          vim.api.nvim_win_set_width(win, entry.width)
        end
        if type(entry.height) == "number" then
          vim.api.nvim_win_set_height(win, entry.height)
        end
      end
    end
  end
end

function M.autoresize(config)
  local winid = vim.api.nvim_get_current_win()

  if not is_normal_window(winid) then
    return
  end

  -- Skip entirely when the focused window is ignored or has a fixed size
  if is_ignored(config, winid) then
    return
  end

  local path = layout.find_path(vim.fn.winlayout(), winid)
  if not path then
    return
  end

  local width_tracks = layout.collect_tracks(path, winid, "row")
  local height_tracks = layout.collect_tracks(path, winid, "col")

  local total_width = vim.o.columns
  local total_height = usable_editor_height()

  -- Fixed/ignored windows (e.g. sidekick / dap-view terminals) are never resized.
  -- Subtract their size from the budget and distribute only the remaining space
  -- among the non-fixed tracks. This lets the focused window grow to fill the gap
  -- WITHOUT shrinking a fixed window -- which previously forced a terminal reflow.
  local fixed_width, nonfixed_width_count = 0, 0
  for _, track in ipairs(width_tracks) do
    if is_normal_window(track.winid) and is_fixed_win(config, track.winid) then
      fixed_width = fixed_width + vim.api.nvim_win_get_width(track.winid)
    else
      nonfixed_width_count = nonfixed_width_count + 1
    end
  end
  local fixed_height, nonfixed_height_count = 0, 0
  for _, track in ipairs(height_tracks) do
    if is_normal_window(track.winid) and is_fixed_win(config, track.winid) then
      fixed_height = fixed_height + vim.api.nvim_win_get_height(track.winid)
    else
      nonfixed_height_count = nonfixed_height_count + 1
    end
  end

  local other_width_count = math.max(nonfixed_width_count - 1, 1)
  local other_height_count = math.max(nonfixed_height_count - 1, 1)

  local focused_minw = config.focusedwindow_minwidth > 0
      and config.focusedwindow_minwidth
    or config.minwidth
  local focused_minh = config.focusedwindow_minheight > 0
      and config.focusedwindow_minheight
    or config.minheight

  -- Available space = total minus fixed windows minus the separators between every
  -- window in the track (n windows -> n-1 separator columns/rows).
  local avail_width =
    math.max(total_width - fixed_width - math.max(#width_tracks - 1, 0), 1)
  local avail_height =
    math.max(total_height - fixed_height - math.max(#height_tracks - 1, 0), 1)

  -- Focused window takes all remaining space when it's the only non-fixed one;
  -- otherwise width_ratio of it, clamped to its min but leaving the others minwidth.
  -- The min is baked in here (not re-applied in the loop) so the budget stays exact.
  local focus_width, focus_height
  if nonfixed_width_count <= 1 then
    focus_width = avail_width
  else
    focus_width =
      math.max(math.floor(avail_width * config.width_ratio), focused_minw)
    focus_width = math.min(
      focus_width,
      math.max(avail_width - other_width_count * config.minwidth, 1)
    )
  end
  if nonfixed_height_count <= 1 then
    focus_height = avail_height
  else
    focus_height =
      math.max(math.floor(avail_height * config.height_ratio), focused_minh)
    focus_height = math.min(
      focus_height,
      math.max(avail_height - other_height_count * config.minheight, 1)
    )
  end

  local other_width =
    math.floor((avail_width - focus_width) / other_width_count)
  local other_height =
    math.floor((avail_height - focus_height) / other_height_count)

  -- Save cmdheight before resizing: sequential nvim_win_set_height calls can
  -- temporarily overflow available vertical space, causing Neovim to shrink
  -- cmdheight as a side effect. Restore it afterwards.
  local cmdheight = vim.o.cmdheight
  local saved = save_fixed_win_dims(config)

  -- Two passes: when the focused window is far from the previously focused window,
  -- the first pass can collapse intermediate windows (e.g. win4→win1 collapses win2
  -- because win4's freed space lands on win3, then win1's expansion drains win2).
  -- The second pass corrects any such windows using the space that redistributed.
  for _ = 1, 2 do
    for _, track in ipairs(width_tracks) do
      if
        not track.focused
        and is_normal_window(track.winid)
        and not is_fixed_win(config, track.winid)
      then
        vim.api.nvim_win_set_width(
          track.winid,
          math.max(other_width, config.minwidth)
        )
      end
    end
    for _, track in ipairs(height_tracks) do
      if
        not track.focused
        and is_normal_window(track.winid)
        and not is_fixed_win(config, track.winid)
      then
        vim.api.nvim_win_set_height(
          track.winid,
          math.max(other_height, config.minheight)
        )
      end
    end
    vim.api.nvim_win_set_width(winid, math.max(focus_width, focused_minw))
    vim.api.nvim_win_set_height(winid, math.max(focus_height, focused_minh))
  end

  restore_fixed_win_dims(saved)
  apply_fixed_wins(config)
  vim.o.cmdheight = cmdheight
end

function M.equalise()
  vim.api.nvim_exec2("wincmd =", { output = false })
end

function M.maximise(config)
  local winid = vim.api.nvim_get_current_win()

  -- Same guard as autoresize: never maximise an ignored window. Without this,
  -- setting the (ignored) focused window to full size collapses every other
  -- window, and the post-restore only fixes the ignored window itself.
  if not is_normal_window(winid) or is_ignored(config, winid) then
    return
  end

  local saved = save_fixed_win_dims(config)

  vim.api.nvim_win_set_width(winid, vim.o.columns)
  vim.api.nvim_win_set_height(winid, usable_editor_height())

  restore_fixed_win_dims(saved)
end

-- Renamed `type` → `mode` to avoid shadowing the Lua built-in
function M.resize(config, mode)
  mode = mode or "autoresize"
  if utils.is_disabled() or not config.autoresize.enable then
    -- Setting minwidth/minheight must be done before setting width/height
    -- to avoid errors when winminwidth and winminheight are larger than 1.
    vim.o.winminwidth = 1
    vim.o.winminheight = 1
    vim.o.winwidth = 1
    vim.o.winheight = 1
    return
  else
    if
      config.autoresize.minwidth > 0
      and config.autoresize.focusedwindow_minwidth <= 0
    then
      if vim.o.winwidth < config.autoresize.minwidth then
        vim.o.winwidth = config.autoresize.minwidth
      end
      vim.o.winminwidth = config.autoresize.minwidth
    end
    if
      config.autoresize.minheight > 0
      and config.autoresize.focusedwindow_minheight <= 0
    then
      if vim.o.winheight < config.autoresize.minheight then
        vim.o.winheight = config.autoresize.minheight
      end
      vim.o.winminheight = config.autoresize.minheight
    end
  end

  M[mode](config.autoresize)
end

return M
