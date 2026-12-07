return {
  "lewis6991/gitsigns.nvim",
  cond = not vim.g.vscode,
  enabled = true,
  event = "VeryLazy",
  config = function()
    require("gitsigns").setup({
      preview_config = { border = "rounded" },
      on_attach = function(bufnr)
        local gitsigns = require("gitsigns")
        local re = require("utils.remaps")
        re.add_to_wk({
          lhs = "<leader>h",
          group = "Gitsigns",
          mode = { "n", "v" },
        })

        local function map(mode, l, r, desc, opts)
          opts = opts or {}
          opts.buffer = bufnr
          re.noremap(mode, l, r, desc, opts)
        end

        -- Navigation
        map("n", "]h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]h", bang = true })
          else
            gitsigns.nav_hunk("next")
          end
        end, "Go to next hunk")

        map("n", "[h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[h", bang = true })
          else
            gitsigns.nav_hunk("prev")
          end
        end, "Go to prev hunk")

        -- Actions
        map("n", "<leader>hs", gitsigns.stage_hunk, "Stage hunk")
        map("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")

        map("v", "<leader>hs", function()
          gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Stage selected hunk")

        map("v", "<leader>hr", function()
          gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Reset selected hunk")

        map("n", "<leader>hS", gitsigns.stage_buffer, "Stage buffer hunks")
        map("n", "<leader>hR", gitsigns.reset_buffer, "Reset buffer hunks")
        map("n", "<leader>hp", gitsigns.preview_hunk, "Preview hunk")
        map(
          "n",
          "<leader>hi",
          gitsigns.preview_hunk_inline,
          "Preview hunk inline"
        )

        map("n", "<leader>hb", function()
          gitsigns.blame_line({ full = true })
        end, "Show line blame")

        map("n", "<leader>hd", gitsigns.diffthis, "Show diff of current buffer")

        map("n", "<leader>hq", gitsigns.setqflist, "Set quickfix locations")
        map("n", "<leader>hQ", function()
          gitsigns.setqflist("all")
        end, "Set quickfix locations for project")

        -- Toggles
        map(
          "n",
          "<leader>hB",
          gitsigns.toggle_current_line_blame,
          "Toggle current line blame"
        )
        map(
          "n",
          "<leader>hw",
          gitsigns.toggle_word_diff,
          "Toggle intra-line word-diff"
        )

        -- Text object
        map({ "o", "x" }, "ih", gitsigns.select_hunk, "Select hunk")
      end,
    })
  end,
}
