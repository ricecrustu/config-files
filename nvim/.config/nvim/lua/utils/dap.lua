local M = {}

--          ╭─────────────────────────────────────────────────────────╮
--          │                Dap and dap-view helpers                 │
--          ╰─────────────────────────────────────────────────────────╯
local dapview_filetypes = { ["dap-view"] = true, ["dap-view-term"] = true }
local function is_dapview_win(winid)
  local buf = vim.api.nvim_win_get_buf(winid)
  return dapview_filetypes[vim.bo[buf].filetype] == true
end

local function usable(win)
  return vim.api.nvim_win_get_config(win).relative == "" -- not floating
    and not is_dapview_win(win)
    and not vim.wo[win].winfixbuf
end

-- Chooses where the debugger source should land. Returns a normal, editable
-- window -- never a dap-view, floating, or `winfixbuf` window (which would raise
-- E1513) -- preferring a window that already shows the buffer, then the
-- most-recently-used one. Returns nil if no eligible window is open.
local function pick_source_win(bufnr)
  -- 1) Reuse a window that already shows this buffer, so the source stays put.
  for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
    if usable(win) then
      return win
    end
  end

  -- 2) Otherwise the most-recently-used eligible window (by its buffer's lastused).
  local target, best_used = nil, -1
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if usable(win) then
      local used = vim.fn.getbufinfo(vim.api.nvim_win_get_buf(win))[1].lastused
      if used > best_used then
        target, best_used = win, used
      end
    end
  end
  return target
end

-- dap-view `switchbuf` hook: signature (bufnr, winnr) -> winid?. Just returns a
-- window for dap-view to use; nil lets dap-view open its own split.
function M.latest_non_dapview_win(bufnr, _winnr)
  return pick_source_win(bufnr)
end

-- nvim-dap `switchbuf` hook: signature (bufnr, line, column). Unlike dap-view's
-- switchbuf (which returns a winid), this must perform the jump itself: it picks
-- the window, then sets the buffer and cursor, creating a split if none is open.
function M.dap_jump(bufnr, line, column)
  local target = pick_source_win(bufnr)
  if not target then
    vim.cmd("topleft vsplit")
    target = vim.api.nvim_get_current_win()
  end
  vim.api.nvim_win_set_buf(target, bufnr)
  vim.api.nvim_set_current_win(target)
  pcall(
    vim.api.nvim_win_set_cursor,
    target,
    { line, math.max((column or 1) - 1, 0) }
  )
end

return M
