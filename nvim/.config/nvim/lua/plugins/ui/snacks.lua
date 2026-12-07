local helper = require("utils.snacks")

return {
  "folke/snacks.nvim",
  cond = not vim.g.vscode,
  priority = 1000,
  lazy = false,
  opts = {
    dashboard = { enabled = true },
    notifier = { enabled = true },
    statuscolumn = { enabled = true },
    indent = { enabled = true },
    input = { enabled = true },
    scope = { enabled = true },
    scroll = { enabled = true },
    words = { enabled = false },
    explorer = { enabled = true, replace_netrw = true },
    quickfile = { enabled = true, exclude = { "latex" } },
    bigfile = {
      enabled = true,
      size = 2 * 1024 * 1024, --2MB
      line_length = 10000, -- average line length (useful for minified files)
      setup = function(ctx)
        if vim.fn.exists(":NoMatchParen") ~= 0 then
          vim.cmd([[NoMatchParen]])
        end
        Snacks.util.wo(
          0,
          { foldmethod = "manual", statuscolumn = "", conceallevel = 0 }
        )
        vim.b.completion = false
        vim.b.disable_autoformat = false
        vim.schedule(function()
          if vim.api.nvim_buf_is_valid(ctx.buf) then
            vim.bo[ctx.buf].syntax = ctx.ft
          end
        end)
      end,
    },
    scratch = {
      root = vim.fn.stdpath("config") .. "/scratch",
      ft = function()
        local filetype = vim.bo.filetype
        local ft_map = { jsonl = "json", bigfile = "json" }
        if vim.bo.buftype == "" and filetype ~= "" then
          return ft_map[filetype] or filetype
        end
        return "markdown"
      end,
      win_by_ft = {
        json = { wo = { wrap = true, conceallevel = 0 } },
        markdown = { wo = { wrap = true } },
        python = {
          keys = {
            ["run"] = {
              "<cr>",
              helper.run_python_uv,
              mode = { "n", "x" },
              desc = "Run python code",
            },
          },
        },
      },
    },
    picker = {
      enabled = true,
      matcher = { frecency = true },
      sources = {
        files = { hidden = true, follow = true },
        grep = { hidden = true, follow = true },
        grep_word = { hidden = true, follow = true },
      },
      actions = {
        sidekick_send = function(...)
          return require("sidekick.cli.picker.snacks").send(...)
        end,
        yank_file = { action = "yank", field = "file" },
      },
      win = {
        input = {
          keys = {
            ["<a-a>"] = { "sidekick_send", mode = { "n", "i" } },
            ["<a-y>"] = { "yank", mode = { "n", "i" } },
            ["<a-s-y>"] = { "yank_file", mode = { "n", "i" } },
          },
        },
      },
    },
    terminal = {
      win = {
        keys = {
          nav_h = {
            "<C-h>",
            helper.term_nav("h"),
            desc = "Go to Left Window",
            expr = true,
            mode = "t",
          },
          nav_j = {
            "<C-j>",
            helper.term_nav("j"),
            desc = "Go to Lower Window",
            expr = true,
            mode = "t",
          },
          nav_k = {
            "<C-k>",
            helper.term_nav("k"),
            desc = "Go to Upper Window",
            expr = true,
            mode = "t",
          },
          nav_l = {
            "<C-l>",
            helper.term_nav("l"),
            desc = "Go to Right Window",
            expr = true,
            mode = "t",
          },
          kill = {
            "<C-q>",
            function(self)
              self:close() -- buf == scratch_buf, so this wipes the buffer and kills the job
            end,
            desc = "Delete terminal buffer",
            mode = "n",
          },
        },
      },
    },
    image = {
      doc = { inline = false, float = false },
      -- convert = {
      -- 	magick = {
      -- 		math = {"-density", 192, "{src}[{page}]", "-trim", "+repage", "-bordercolor", "none", "-border", "0x5",},
      -- 	},
      -- },
      math = {
        enabled = true,
        latex = { font_size = "normalsize" },
      },
    },
    styles = {
      scratch = { width = 0.6, height = 0.6 },
      input = { relative = "cursor", row = -3, col = 0 },
    },
  },
  -- stylua: ignore
  keys = {
    -- Top Pickers & Explorer
    { "<leader><space>", function() Snacks.picker.smart() end,                                   desc = "Smart Find Files", },
    { "<leader>,",       function() Snacks.picker.buffers() end,                                 desc = "Buffers", },
    { "<leader>/",       function() Snacks.picker.grep() end,                                    desc = "Grep", },
    { "<leader>:",       function() Snacks.picker.command_history() end,                         desc = "Command History", },
    { "<leader>n",       function() Snacks.picker.notifications() end,                           desc = "Notification History", },
    { "<leader>te",      function() Snacks.explorer() end,                                       desc = "File Explorer", },
    -- find
    { "<leader>fb",      function() Snacks.picker.buffers() end,                                 desc = "Buffers", },
    { "<leader>fc",      function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find Config File", },
    { "<leader>ff",      function() Snacks.picker.files() end,                                   desc = "Find Files", },
    { "<leader>fg",      function() Snacks.picker.git_files() end,                               desc = "Find Git Files", },
    { "<leader>fp",      function() Snacks.picker.projects() end,                                desc = "Projects", },
    { "<leader>fr",      function() Snacks.picker.recent() end,                                  desc = "Recent", },
    -- git
    { "<leader>gb",      function() Snacks.picker.git_branches() end,                            desc = "Git Branches", },
    { "<leader>gB",      function() Snacks.gitbrowse() end,               desc                             = "Git Browse",                mode = { "n", "v" }, },
    { "<leader>gl",      function() Snacks.picker.git_log() end,                                 desc = "Git Log", },
    { "<leader>gL",      function() Snacks.picker.git_log_line() end,                            desc = "Git Log Line", },
    { "<leader>gs",      function() Snacks.picker.git_status() end,                              desc = "Git Status", },
    { "<leader>gS",      function() Snacks.picker.git_stash() end,                               desc = "Git Stash", },
    { "<leader>gd",      function() Snacks.picker.git_diff() end,                                desc = "Git Diff (Hunks)", },
    { "<leader>gf",      function() Snacks.picker.git_log_file() end,                            desc = "Git Log File", },
    { "<leader>gg",      function() Snacks.lazygit() end,                 desc                             = "Lazygit", },
    -- Grep
    { "<leader>sb",      function() Snacks.picker.lines() end,                                   desc = "Buffer Lines", },
    { "<leader>sB",      function() Snacks.picker.grep_buffers() end,                            desc = "Grep Open Buffers", },
    { "<leader>sg",      function() Snacks.picker.grep() end,                                    desc = "Grep", },
    { "<leader>sw",      function() Snacks.picker.grep_word() end,                               desc = "Visual selection or word", mode = { "n", "x" }, },
    -- search
    { '<leader>s"',      function() Snacks.picker.registers() end,                               desc = "Registers", },
    { "<leader>s/",      function() Snacks.picker.search_history() end,                          desc = "Search History", },
    { "<leader>sa",      function() Snacks.picker.autocmds() end,                                desc = "Autocmds", },
    { "<leader>sb",      function() Snacks.picker.lines() end,                                   desc = "Buffer Lines", },
    { "<leader>sc",      function() Snacks.picker.command_history() end,                         desc = "Command History", },
    { "<leader>sC",      function() Snacks.picker.commands() end,                                desc = "Commands", },
    { "<leader>sd",      function() Snacks.picker.diagnostics() end,                             desc = "Diagnostics", },
    { "<leader>sD",      function() Snacks.picker.diagnostics_buffer() end,                      desc = "Buffer Diagnostics", },
    { "<leader>sh",      function() Snacks.picker.help() end,                                    desc = "Help Pages", },
    { "<leader>sH",      function() Snacks.picker.highlights() end,                              desc = "Highlights", },
    { "<leader>si",      function() Snacks.picker.icons() end,                                   desc = "Icons", },
    { "<leader>sj",      function() Snacks.picker.jumps() end,                                   desc = "Jumps", },
    { "<leader>sk",      function() Snacks.picker.keymaps() end,                                 desc = "Keymaps", },
    { "<leader>sl",      function() Snacks.picker.loclist() end,                                 desc = "Location List", },
    { "<leader>sm",      function() Snacks.picker.marks() end,                                   desc = "Marks", },
    { "<leader>sM",      function() Snacks.picker.man() end,                                     desc = "Man Pages", },
    { "<leader>sp",      function() Snacks.picker.lazy() end,                                    desc = "Search for Plugin Spec", },
    { "<leader>sq",      function() Snacks.picker.qflist() end,                                  desc = "Quickfix List", },
    { "<leader>sR",      function() Snacks.picker.resume() end,                                  desc = "Resume", },
    { "<leader>su",      function() Snacks.picker.undo() end,                                    desc = "Undo History", },
    { "<leader>uC",      function() Snacks.picker.colorschemes() end,                            desc = "Colorschemes", },
    { "<leader>sn",      function() Snacks.picker.lsp_symbols({filter={default=true}}) end,      desc = "Document Symbols", },
    -- LSP
    { "gd",              function() Snacks.picker.lsp_definitions() end,                         desc = "Goto Definition", },
    { "gD",              function() Snacks.picker.lsp_declarations() end,                        desc = "Goto Declaration", },
    { "grr",             function() Snacks.picker.lsp_references() end,                          desc = "References", nowait = true, },
    { "gri",             function() Snacks.picker.lsp_implementations() end,                     desc = "Goto Implementation", },
    { "grt",             function() Snacks.picker.lsp_type_definitions() end,                    desc = "Goto Type Definition", },
    { "<leader>ss",      function() Snacks.picker.lsp_symbols() end,                             desc = "LSP Symbols", },
    { "<leader>sS",      function() Snacks.picker.lsp_workspace_symbols() end,                   desc = "LSP Workspace Symbols", },
    -- Other
    { "<leader>i",       function() Snacks.image.hover() end,                                    desc = "Show image/math under cursor", ft={"tex", "markdown", "typst"} },
    { "<leader>z",       function() Snacks.zen() end,                                            desc = "Toggle Zen Mode", },
    { "<leader>Z",       function() Snacks.zen.zoom() end,                                       desc = "Toggle Zoom", },
    { "<leader>.",       function() Snacks.scratch() end,                                        desc = "Toggle Scratch Buffer", },
    { "<leader>S",       function() Snacks.scratch.select() end,                                 desc = "Select Scratch Buffer", },
    { "<leader>n",       function() Snacks.notifier.show_history() end,                          desc = "Notification History", },
    { "<leader>bd",      function() Snacks.bufdelete() end,                                      desc = "Delete active fuffer", },
    {
      "<leader>bD",
      function()
        local ut = require("utils.helpers")
        Snacks.bufdelete.delete({ filter = ut.buf_not_visible })
      end,
      desc = "Delete hidden buffers",
    },
    { "<leader>fR", function() Snacks.rename.rename_file() end,      desc = "Rename File", },
    { "<leader>un", function() Snacks.notifier.hide() end,           desc = "Dismiss All Notifications", },
    { "<c-/>",      function() Snacks.terminal() end,                desc = "Toggle Terminal", },
    { "<c-_>",      function() Snacks.terminal() end,                desc = "which_key_ignore", },
    {
      "<leader>N",
      desc = "Neovim News",
      function()
        Snacks.win({ file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1], width = 0.6, height = 0.6, wo = { spell = false, wrap = false, signcolumn = "yes", statuscolumn = " ", conceallevel = 3, }, })
      end,
    },
  },
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        -- Setup some globals for debugging (lazy-loaded)
        _G.dd = function(...)
          Snacks.debug.inspect(...)
        end
        _G.bt = function()
          Snacks.debug.backtrace()
        end
        vim.print = _G.dd -- Override print to use snacks for `:=` command

        vim.opt.statuscolumn = [[%!v:lua.require'snacks.statuscolumn'.get()]]

        -- Create some toggle mappings
        Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
        Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
        Snacks.toggle
          .option("relativenumber", { name = "Relative Number" })
          :map("<leader>uL")
        Snacks.toggle.diagnostics():map("<leader>ud")
        Snacks.toggle.line_number():map("<leader>ul")
        Snacks.toggle
          .option(
            "conceallevel",
            { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 }
          )
          :map("<leader>uc")
        Snacks.toggle.treesitter():map("<leader>uT")
        Snacks.toggle
          .option(
            "background",
            { off = "light", on = "dark", name = "Dark Background" }
          )
          :map("<leader>ub")
        Snacks.toggle.inlay_hints():map("<leader>uh")
        Snacks.toggle.indent():map("<leader>ug")
        Snacks.toggle.dim():map("<leader>uD")
        Snacks.toggle.zoom():map("<leader>wm"):map("<leader>uZ")
        Snacks.toggle.zen():map("<leader>uz")
      end,
    })
  end,
}
