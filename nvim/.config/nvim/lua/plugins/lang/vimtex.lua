return {
  "lervag/vimtex",
  cond = not vim.g.vscode,
  enabled = true,
  lazy = false, -- we don't want to lazy load VimTeX
  config = function()
    local r = require("utils.remaps")

    vim.g.vimtex_view_method = "sioyek"
    vim.g.vimtex_imaps_enabled = 0
    -- vim.g.vimtex_preview_enabled = 1

    --quickfix settings
    vim.g.vimtex_quickfix_open_on_warning = 0 --  don't open quickfix if there are only warnings
    vim.g.vimtex_quickfix_ignore_filters = {
      "Underfull",
      "Overfull",
      "LaTeX Warning: .\\+ float specifier changed to",
      "Package hyperref Warning: Token not allowed in a PDF string",
    }
    vim.g.vimtex_syntax_conceal = {
      fancy = 0,
      styles = 0,
      spacing = 0,
      texTabularChar = 0,
      math_fracs = 0,
    }

    r.add_to_wk({ lhs = "<localLeader>l", group = "VimTeX", icon = "" })
    -- r.add_to_wk({ lhs = "<localLeader>d", group = "VimTeX delete", icon = "" })
    -- r.ftmap("tex", "n", "<localLeader>de", "<plug>(vimtex-env-delete)", "Delete env")
    -- r.ftmap("tex", "n", "<localLeader>dc", "<plug>(vimtex-cmd-delete)", "Delete command")
    -- r.ftmap("tex", "n", "<localLeader>d$", "<plug>(vimtex-env-delete-math)", "Delete surround math")
    -- r.ftmap("tex", "n", "<localLeader>dd", "<plug>(vimtex-delim-delete)", "Delete surround delim")
    --
    -- r.add_to_wk({ lhs = "<localLeader>c", group = "VimTeX change", icon = "" })
    -- r.ftmap("tex", "n", "<localLeader>ce", "<plug>(vimtex-env-change)", "Change env")
    -- r.ftmap("tex", "n", "<localLeader>cc", "<plug>(vimtex-cmd-change)", "Change command")
    -- r.ftmap("tex", "n", "<localLeader>c$", "<plug>(vimtex-env-change-math)", "Change math")
    -- r.ftmap("tex", "n", "<localLeader>cd", "<plug>(vimtex-delim-change-math)", "Change delim")
    --
    -- r.add_to_wk({ lhs = "<localLeader>t", group = "VimTeX toggle" })
    -- r.ftmap("tex", { "n", "x" }, "<localLeader>tf", "<plug>(vimtex-cmd-toggle-frac)", "Toggle fraction")
    -- r.ftmap("tex", "n", "<localLeader>tc", "<plug>(vimtex-cmd-toggle-star)", "Toggle command star")
    -- r.ftmap("tex", "n", "<localLeader>ts", "<plug>(vimtex-env-toggle-star)", "Toggle env star")
    -- r.ftmap("tex", "n", "<localLeader>te", "<plug>(vimtex-env-toggle)", "Toggle env")
    -- r.ftmap("tex", "n", "<localLeader>t$", "<plug>(vimtex-env-toggle-math)", "Toggle math")
    -- r.ftmap("tex", "n", "<localLeader>tb", "<plug>(vimtex-env-toggle-break)", "Toggle break")
    -- r.ftmap("tex", { "n", "x" }, "<localLeader>td", "<plug>(vimtex-delim-toggle-modifier)", "Toggle delim modifier")
    -- r.ftmap(
    -- 	"tex",
    -- 	{ "n", "x" },
    -- 	"<localLeader>tD",
    -- 	"<plug>(vimtex-delim-toggle-modifier-reverse)",
    -- 	"Toggle delim modifier reverse"
    -- )
  end,
}
