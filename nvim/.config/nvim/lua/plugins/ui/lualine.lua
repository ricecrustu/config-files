return {
  "nvim-lualine/lualine.nvim",
  cond = not vim.g.vscode,
  enabled = true,
  event = "VeryLazy",
  dependencies = {
    "echasnovski/mini.nvim",
  },
  config = function()
    local lualine = require("lualine")
    local lazy_status = require("lazy.status")
    local icon = require("mini.icons")
    local ut = require("utils.helpers")
    local colors = require("catppuccin.palettes").get_palette("mocha")

    icon.mock_nvim_web_devicons()

    -- ────────────────────── costumized build_in ───────────────────────
    local mode = {
      "mode",
      fmt = require("utils.lualine").get_mode,
    }

    local diff = {
      "diff",
      colored = true,
      symbols = { added = " ", modified = " ", removed = " " }, -- changes diff symbols
      color = { bg = "NONE" },
    }

    local diagnostics = {
      "diagnostics",
      symbols = { error = " ", warn = " ", info = " ", hint = " " },
      sections = { "error", "warn", "info", "hint" },
      color = { bg = "NONE" },
    }

    local filename = {
      "filename",
      file_status = true,
      path = 4,
      padding = { left = 0 },
    }
    local fileformat = { "fileformat", color = { fg = colors.mauve } }

    local searchcount =
      { "searchcount", icon = "", color = { fg = colors.sky } }

    -- ─────────────────────── customized modules ───────────────────────
    -- ── python env ────────────────────────────────────────────────────
    local function pyenv()
      local venv = require("whichpy.envs").current_selected_name()
      if not venv then
        return ""
      end

      if string.find(venv, "%.venv") then
        venv = vim.fn.fnamemodify(venv, ":h:t")
      elseif string.find(venv, "envs") then
        venv = vim.fn.fnamemodify(venv, ":t")
      end
      return "🐍" .. venv
    end

    local function is_python_file()
      return vim.bo.filetype == "python"
    end

    local python_env = { pyenv, cond = is_python_file }

    -- ── macro_recording ───────────────────────────────────────────────
    local function macro_recording()
      local reg = vim.fn.reg_recording()
      if reg == "" then
        return ""
      end
      return "" .. reg
    end

    local macro = { macro_recording, color = { fg = colors.maroon } }

    -- ── separator ─────────────────────────────────────────────────────
    local function has_diagnostics()
      return #vim.diagnostic.get(0) > 0
    end

    local function is_modified()
      local gs = vim.b.gitsigns_status
      return gs ~= nil and gs ~= ""
    end

    local function lsep()
      return ""
    end

    local function rsep()
      return ""
    end

    local left_sep = {
      lsep,
      cond = is_modified,
      padding = 0,
      color = { bg = "None", fg = colors.subtext0 },
    }
    local right_sep = {
      rsep,
      cond = has_diagnostics,
      padding = 0,
      color = { bg = "None", fg = colors.subtext0 },
    }

    -- ── Lazy status updates ───────────────────────────────────────────
    local lazy_update = { lazy_status.updates, cond = lazy_status.has_updates }

    -- ── dap-view statusline ───────────────────────────────────────────
    local function sepline()
      return string.rep("-", vim.fn.winwidth(0) - 2)
    end

    local function is_dap_view()
      return vim.list_contains(ut.lualine_nofocus, vim.bo[0].filetype)
    end

    local function not_dap_view()
      if is_dap_view() then
        return false
      end
      return true
    end

    -- ────────────────────── setup configuration ───────────────────────
    lualine.setup({
      options = {
        always_divide_middle = false,
        section_separators = "",
        component_separators = { left = "", right = "" },
        ignore_focus = ut.lualine_nofocus,
        disabled_filetypes = {
          statusline = ut.lualine_ignored_ft,
        },
      },
      sections = {
        lualine_a = { mode },
        lualine_b = { "branch", diff, left_sep, diagnostics },
        lualine_c = { right_sep, fileformat, filename, macro, searchcount },
        lualine_x = { lazy_update, "encoding", "filetype", python_env },
      },
      inactive_sections = {
        lualine_c = {
          { "filename", cond = not_dap_view, path = 1 },
          { sepline, cond = is_dap_view },
        },
        lualine_x = { { "location", cond = not_dap_view } },
      },
    })
  end,
}
