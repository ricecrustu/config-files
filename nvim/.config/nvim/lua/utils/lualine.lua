local M = {}

--          ╭─────────────────────────────────────────────────────────╮
--          │                     Lualine helpers                     │
--          ╰─────────────────────────────────────────────────────────╯

-- -- Function to get the current mode indicator as a single character
function M.get_mode()
  -- Map of modes to their respective shorthand indicators
  local mode_map = {
    n = "", -- Normal mode
    i = "", -- Insert mode
    v = "", -- Visual mode
    [""] = "", -- Visual block mode
    V = "", -- Visual line mode
    c = "", -- Command-line mode
    no = "", -- NInsert mode
    s = "󰒇", -- Select mode
    S = "󰒇", -- Select line mode
    ic = "", -- Insert mode (completion)
    R = "󰬲", -- Replace mode
    Rv = "󰬲", -- Virtual Replace mode
    cv = "", -- Command-line mode
    ce = "", -- Ex mode
    r = "", -- Prompt mode
    rm = "M", -- More mode
    ["r?"] = "", -- Confirm mode
    ["!"] = "", -- Shell mode
    t = "", -- Terminal mode
  }
  -- Return the mode shorthand or [UNKNOWN] if no match
  return mode_map[vim.fn.mode()] or "[UNKNOWN]"
end

return M
