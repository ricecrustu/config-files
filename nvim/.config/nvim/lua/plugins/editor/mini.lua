return {
  {
    "echasnovski/mini.nvim",
    event = "VeryLazy",
    version = false,
    config = function()
      local r = require("utils.remaps")
      local ut = require("utils.mini")
      local hp = require("utils.helpers")

      require("mini.move").setup()

      require("mini.align").setup()

      require("mini.comment").setup()

      require("mini.splitjoin").setup()

      -- ────────────────────── Mini.pairs config ───────────────────────
      require("mini.pairs").setup({
        skip_next = [=[[%w%%%'%[%"%.%`%$]]=],
        -- skip autopair when the cursor is inside these treesitter nodes
        skip_ts = { "string" },
        -- skip autopair when next character is closing pair
        -- and there are more closing pairs than opening pairs
        skip_unbalanced = true,
        -- better deal with markdown code blocks
        markdown = true,
      })

      -- ──────────────────── Mini.operators config ─────────────────────
      require("mini.operators").setup({
        -- Evaluate text and replace with output
        evaluate = { prefix = "<M-=>" },
        -- Exchange text regions
        exchange = { prefix = "<M-x>" },
        -- Multiply (duplicate) text
        multiply = { prefix = "<M-m>" },
        -- Replace text with register
        replace = { prefix = "<M-p>" },
        -- Sort text
        sort = { prefix = "gs", func = ut.sort_func },
      })

      -- ───────────────────── Mini.surround config ─────────────────────
      local ts_input = require("mini.surround").gen_spec.input.treesitter
      require("mini.surround").setup({
        mappings = {
          add = "<M-a>", -- Add surrounding in Normal and Visual modes
          delete = "<M-d>", -- Delete surrounding
          find = "<M-f>", -- Find surrounding (to the right)
          find_left = "<M-F>", -- Find surrounding (to the left)
          highlight = "gh", -- Highlight surrounding
          replace = "<M-r>", -- Replace surrounding
        },
        custom_surroundings = {
          f = {
            input = ts_input({
              outer = "@call.outer",
              inner = "@call.inner",
            }),
          },
        },
      })

      --  ──────────────────────── Mini.ai config ────────────────────────
      local ai = require("mini.ai")
      ai.setup({
        n_lines = 500,
        custom_textobjects = {
          o = ai.gen_spec.treesitter({ -- code block
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
          f = ai.gen_spec.treesitter({
            a = "@function.outer",
            i = "@function.inner",
          }), -- function
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }), -- class
          t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" }, -- tags
          d = { "%f[%d]%d+" }, -- digits
          e = { -- Word with case
            {
              "%u[%l%d]+%f[^%l%d]",
              "%f[%S][%l%d]+%f[^%l%d]",
              "%f[%P][%l%d]+%f[^%l%d]",
              "^[%l%d]+%f[^%l%d]",
            },
            "^().*()$",
          },
          g = ut.ai_buffer,
          u = ai.gen_spec.function_call(), -- u for "Usage"
          U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }), -- without dot in function name
        },
      })

      --    ═══════════════════════ For neovim only ════════════════════════
      if not vim.g.vscode then
        require("mini.icons").setup()

        -- ─────────────────── Mini.cursorword config ───────────────────
        -- disable mini.cursorword in visual mode
        vim.api.nvim_create_autocmd("ModeChanged", {
          group = hp.augroup("enable_MiniCursorword"),
          pattern = "*:[vV\x16]*",
          callback = function()
            vim.b.minicursorword_disable = true
          end,
        })

        vim.api.nvim_create_autocmd("ModeChanged", {
          group = hp.augroup("disable_MiniCursorword"),
          pattern = "[vV\x16]*:*",
          callback = function()
            vim.b.minicursorword_disable = false
          end,
        })

        require("mini.cursorword").setup()
        -- change the highlight from underline to bg
        vim.api.nvim_set_hl(
          0,
          "MiniCursorword",
          { ctermbg = 245, bg = "#45475a" }
        )
        vim.api.nvim_set_hl(
          0,
          "MiniCursorwordCurrent",
          { link = "MiniCursorword" }
        )

        -- ──────────────────── Mini.sessions config ────────────────────
        require("mini.sessions").setup({
          directory = "~/.config/nvim/session/",
          autowrite = true,
        })

        vim.api.nvim_create_autocmd("User", {
          group = hp.augroup("autoread_minisession"),
          once = true,
          callback = ut.auto_read,
          desc = "Read MiniSession matching the current directory",
        })

        r.add_to_wk({
          lhs = "<leader>cs",
          group = "MiniSessions",
          icon = "󰘛",
        })
        r.noremap("n", "<leader>R", function()
          MiniSessions.restart()
        end, "Restart Neovim with current session")
        r.noremap("n", "<leader>csw", function()
          local session_name = ut.global_session_name()
          local confirm = hp.confirm_then("Write global MiniSession?")
          if confirm then
            MiniSessions.write(session_name)
          end
        end, "Write global Mini Sessions")
        r.noremap("n", "<leader>csW", function()
          local confirm = hp.confirm_then("Write local MiniSession?")
          if confirm then
            MiniSessions.write("Session.vim")
          end
        end, "Write local Mini Sessions")
        r.noremap("n", "<leader>css", function()
          local cur_session = ut.is_session()
          if cur_session then
            MiniSessions.read(cur_session.name)
          end
        end, "Select Mini Sessions")
        r.noremap("n", "<leader>csf", function()
          vim.cmd("wa")
          MiniSessions.select()
        end, "Select Mini Sessions")
        r.noremap("n", "<leader>csd", function()
          local cur_session = ut.is_session()
          local confirm = hp.confirm_then("Delete current MiniSession?")
          if confirm then
            MiniSessions.delete(cur_session.name, { force = true })
          end
        end, "Delete current Mini Session")

        -- ───────────────────────── Mini.files ─────────────────────────
        require("mini.files").setup({
          windows = { preview = true, width_preview = 80 },
        })
        r.noremap("n", "<leader>e", function()
          if not MiniFiles.close() then
            MiniFiles.open()
          end
        end, "Toggle Mini Files")
        r.noremap("n", "<leader>fe", function()
          MiniFiles.open(vim.api.nvim_buf_get_name(0), false)
          MiniFiles.reveal_cwd()
        end, "Reveal current buffer in cwd")
        r.noremap("n", "<leader>fE", function()
          MiniFiles.open(vim.api.nvim_buf_get_name(0), false)
        end, "Reveal current buffer in explorer")
        r.noremap("n", "<leader>rf", function()
          MiniFiles.open(vim.fn.expand("<cfile>"), false)
          MiniFiles.reveal_cwd()
        end, "Reveal file under cursor in cwd")

        -- split open buffer
        vim.api.nvim_create_autocmd("User", {
          pattern = "MiniFilesBufferCreate",
          callback = function(args)
            local buf_id = args.data.buf_id
            -- Tweak keys to your liking
            ut.mini_map_split(buf_id, "<C-s>", "belowright horizontal")
            ut.mini_map_split(buf_id, "<C-v>", "belowright vertical")
            ut.mini_map_split(buf_id, "<C-t>", "tab")
            ut.mini_map_split(buf_id, "<C-o>", "other")
          end,
        })

        -- Auto set bookmarks
        vim.api.nvim_create_autocmd("User", {
          pattern = "MiniFilesExplorerOpen",
          callback = function()
            ut.auto_bookmarks()
          end,
        })

        vim.api.nvim_create_autocmd("User", {
          pattern = "MiniFilesBufferCreate",
          callback = function(args)
            local buf_id = args.data.buf_id
            r.noremap(
              "n",
              "<localleader>fd",
              ut.toggle_dotfile,
              "Show/Hide dotfiles",
              { buffer = buf_id }
            )
          end,
        })

        vim.api.nvim_create_autocmd("User", {
          pattern = "MiniFilesBufferCreate",
          callback = function(args)
            local buf_id = args.data.buf_id
            r.noremap(
              "n",
              "<localleader>fc",
              ut.toggle_pycache,
              "Show/Hide __pycache__",
              { buffer = buf_id }
            )
          end,
        })

        vim.api.nvim_create_autocmd("User", {
          pattern = "MiniFilesActionRename",
          callback = function(event)
            Snacks.rename.on_rename_file(event.data.from, event.data.to)
          end,
        })

        vim.api.nvim_create_autocmd("User", {
          pattern = "MiniFilesBufferCreate",
          callback = function(args)
            local b = args.data.buf_id
            r.noremap("n", "g~", ut.set_cwd, "Set cwd", { buffer = b })
            r.noremap("n", "gX", ut.ui_open, "OS open", { buffer = b })
            r.noremap(
              "n",
              "g/",
              ut.yank_full_path,
              "Yank full path",
              { buffer = b }
            )
            r.noremap(
              "n",
              "g.",
              ut.yank_relative_path,
              "Yank relative path",
              { buffer = b }
            )
            r.noremap(
              "n",
              "gF",
              ut.grep_in_dir,
              "Grep in current dir",
              { buffer = b }
            )
          end,
        })
      end
    end,
  },
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    event = "VeryLazy",
    opts = { enable_autocmd = false },
  },
}
