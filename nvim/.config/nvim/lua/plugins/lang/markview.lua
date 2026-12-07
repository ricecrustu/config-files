return {
  "OXY2DEV/markview.nvim",
  cond = not vim.g.vscode,
  enabled = true,
  lazy = false,
  dependencies = { "saghen/blink.cmp" },
  config = function()
    vim.g.markview_dark_bg = "1E1E2E"

    local r = require("utils.remaps")
    local presets = require("markview.presets")
    local cmds = require("markview.commands")

    local function by_level(markers)
      return function(buf, item)
        local step = vim.bo[buf] and vim.bo[buf].shiftwidth or 2
        if step == 0 then
          step = 2
        end
        local level = math.floor((item.indent or 0) / step) + 1
        -- cycle if nesting goes deeper than the table
        return markers[((level - 1) % #markers) + 1]
      end
    end

    r.ftmap(
      "markdown",
      "n",
      "<localleader>h",
      cmds.hybridToggle,
      "Toggles Markview hybrid mode for buffer"
    )
    r.ftmap(
      "markdown",
      "n",
      "<localleader>H",
      cmds.linewiseToggle,
      "Toggles Markview linewise mode"
    )

    require("markview").setup({
      latex = { enable = true },
      markdown = {
        horizontal_rules = presets.horizontal_rules.dashed,
        code_blocks = { style = "block", min_width = 80, sign = false },
        tables = presets.tables.rounded,

        headings = {
          shift_width = 0,
          heading_2 = { style = "label" },
          heading_3 = { style = "label" },
          heading_4 = { style = "label" },
          heading_5 = { style = "label" },
          heading_6 = { style = "label" },
        },

        list_items = {
          shift_width = 2,
          marker_minus = { text = by_level({ "", "", "", "" }) },
        },
      },

      markdown_inline = {
        checkboxes = {
          checked = { text = "", scope_hl = "CheckboxStrike" },
          unchecked = { text = "" },
          ["-"] = { scope_hl = "MarkviewCheckboxCancelled" },
          ["/"] = { hl = "MarkviewPalette7Fg" },
        },

        embed_files = {
          default = { icon = " " },
          ["^#+"] = { icon = "󱅿 " },
          ["%.py$"] = { icon = " " },
          ["%.lua$"] = { icon = "󰢱 " },
          ["%.txt$"] = { icon = "󰦨 " },
          ["%.json$"] = { icon = " " },
        },

        hyperlinks = {
          ["%.py$"] = { icon = " " },
          ["%.py[:#][%dL:%-]+$"] = { icon = "󰌠 " },
          ["%.lua$"] = { icon = "󰢱 " },
          ["%.lua[:#][%dL:%-]+$"] = { icon = "󰢱 " },
          ["%.txt$"] = { icon = "󰦨 " },
          ["%.txt[:#][%dL:%-]+$"] = { icon = "󰦨 " },
          ["%.json$"] = { icon = " " },
          ["%.json[:#][%dL:%-]+$"] = { icon = " " },
        },

        footnotes = {
          default = { icon = " " },
          -- Numbered footnotes.
          ["^%d+$"] = { icon = " " },
        },

        internal_links = { default = { icon = "󱅿 " } },
      },

      preview = {
        hybrid_modes = { "n", "i" },
        linewise_hybrid_mode = false,
      },
    })

    -- Keep a checkbox's scope_hl on its OWN line only. markview applies it to every
    -- line of the list item, and nested lists are part of the parent's text, so
    -- children would otherwise inherit the checkbox colour.
    local md = require("markview.renderers.markdown")
    local orig_list_item = md.list_item

    md.list_item = function(buffer, item)
      if not item.checkbox then
        return orig_list_item(buffer, item)
      end

      local row0 = item.range.row_start
      local real = vim.api.nvim_buf_set_extmark
      -- drop only the highlight marks this call would place on lines below its own
      vim.api.nvim_buf_set_extmark = function(buf, ns, row, col, opts)
        if row > row0 and opts and opts.hl_group then
          return 0
        end
        return real(buf, ns, row, col, opts)
      end

      local ok, err = pcall(orig_list_item, buffer, item)
      vim.api.nvim_buf_set_extmark = real -- always restore, even on error
      if not ok then
        error(err)
      end
    end
  end,
}
