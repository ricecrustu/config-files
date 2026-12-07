return {
  {
    "mfussenegger/nvim-dap",
    event = "VeryLazy",
    dependencies = {
      -- Creates a beautiful debugger UI
      -- "igorlfs/nvim-dap-view",
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",

      -- Installs the debug adapters for you
      "williamboman/mason.nvim",
      "jay-babu/mason-nvim-dap.nvim",

      -- Add your own debuggers here
      { "mfussenegger/nvim-dap-python", event = "VeryLazy" },

      "Weissle/persistent-breakpoints.nvim",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup()

      dap.configurations = {
        python = {
          {
            type = "python",
            request = "launch",
            name = "Launch file from workspace",
            program = "${file}",
            cwd = "${workspaceFolder}",
            console = "integratedTerminal",
          },
        },
      }

      require("mason-nvim-dap").setup({
        -- Makes a best effort to setup the various debuggers with
        -- reasonable debug configurations
        automatic_setup = true,
        automatic_installation = true,

        -- You can provide additional configuration to the handlers,
        -- see mason-nvim-dap README for more information
        handlers = {},

        -- You'll need to check that you have the required things installed
        -- online, please don't ask me how to install them :)
        ensure_installed = {
          -- Update this to ensure that you have the debuggers for the langs you want
          "debugpy",
        },
      })

      -- Debug signs
      local sign = vim.fn.sign_define

      sign(
        "DapBreakpoint",
        { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" }
      )
      sign(
        "DapBreakpointCondition",
        {
          text = "●",
          texthl = "DapBreakpointCondition",
          linehl = "",
          numhl = "",
        }
      )
      sign(
        "DapBreakpointRejected",
        {
          text = "●",
          texthl = "DapBreakpointRejected",
          linehl = "",
          numhl = "",
        }
      )
      sign(
        "DapLogPoint",
        { text = "◆", texthl = "DapLogPoint", linehl = "", numhl = "" }
      )
      sign(
        "DapStopped",
        { text = "", texthl = "DapStopped", linehl = "debugPC", numhl = "" }
      )

      local r = require("utils.remaps")
      -- Basic debugging keymaps, feel free to change to your liking!
      r.noremap("n", "<leader>dc", dap.continue, "Debug: Start/Continue")
      r.noremap("n", "<leader>di", dap.step_into, "Debug: Step Into")
      r.noremap("n", "<leader>do", dap.step_over, "Debug: Step Over")
      r.noremap("n", "<leader>dO", dap.step_out, "Debug: Step Out")
      r.noremap("n", "<leader>dP", dap.pause, "Debug: Pause")
      r.noremap("n", "<leader>dx", dap.terminate, "Debug: Terminate")
      r.noremap("n", "<leader>dr", dap.run, "Debug: Run")
      r.noremap("n", "<leader>dR", dap.restart, "Debug: Restart")

      -- Toggle to see last session result. Without this, you can't see session output in case of unhandled exception.
      r.noremap(
        "n",
        "<leader>dl",
        dapui.toggle,
        "Debug: See last session result"
      )
      r.noremap(
        { "n", "v" },
        "<leader>dw",
        dapui.elements.watches.add,
        "Debug: Add to watch"
      )

      -- Breakpoint keymaps
      r.noremap("n", "<leader>db", function()
        require("persistent-breakpoints.api").toggle_breakpoint()
      end, "Debug: Toggle Breakpoint")
      r.noremap("n", "<leader>dB", function()
        require("persistent-breakpoints.api").set_conditional_breakpoint()
      end, "Debug: Set conditional Breakpoint")

      -- vim.keymap.set("n", "<leader>dL", dap.list_breakpoints, { desc = "Debug: List Breakpoint" })
      -- vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
      -- vim.keymap.set("n", "<leader>dB", function()
      -- 	dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
      -- end, { desc = "Debug: Set Breakpoint" })

      -- dap ui view options
      local widgets = require("dap.ui.widgets")
      r.noremap({ "n", "v" }, "<leader>dh", widgets.hover, "Debug: Show Hover")
      r.noremap(
        { "n", "v" },
        "<leader>dp",
        widgets.preview,
        "Debug: Show Preview"
      )
      r.noremap("n", "<Leader>df", function()
        widgets.centered_float(widgets.frames)
        -- widgets.sidebar(widgets.frames)
        -- widgets.cursor_float(widgets.frames)
      end, "Debug: View the current frame")
      r.noremap("n", "<Leader>ds", function()
        widgets.centered_float(widgets.scopes)
      end, "Debug: View the current scope")

      ---jump to the window of specified dapui element
      ---@param element string filetype of the element
      local function jump_to_element(element)
        local visible_wins = vim.api.nvim_tabpage_list_wins(0)
        for _, win in ipairs(visible_wins) do
          local buf = vim.api.nvim_win_get_buf(win)
          if vim.bo[buf].filetype == element then
            vim.api.nvim_set_current_win(win)
            return
          end
        end
        vim.notify(
          ("element '%s' not found"):format(element),
          vim.log.levels.WARN
        )
      end

      -- toggle dapui window
      r.noremap("n", "<leader>dts", function()
        jump_to_element("dapui_scopes")
      end, "Debug: Foucus on scopes window")
      r.noremap("n", "<leader>dtw", function()
        jump_to_element("dapui_watches")
      end, "Debug: Foucus on watches window")
      r.noremap("n", "<leader>dtb", function()
        jump_to_element("dapui_breakpoints")
      end, "Debug: Foucus on breakpoints window")
      r.noremap("n", "<leader>dtf", function()
        jump_to_element("dapui_stacks")
      end, "Debug: Foucus on stacks window")
      r.noremap("n", "<leader>dtc", function()
        jump_to_element("dapui_console")
      end, "Debug: Foucus on console window")
      r.noremap("n", "<leader>dtr", function()
        jump_to_element("dap-repl")
      end, "Debug: Foucus on repl window")

      r.noremap("n", "<leader>df", function()
        dapui.float_element(
          "stacks",
          { width = 80, height = 30, enter = true, position = "center" }
        )
      end, "Debug: View current frame")
      r.noremap("n", "<leader>ds", function()
        dapui.float_element(
          "scopes",
          { width = 80, height = 30, enter = true, position = "center" }
        )
      end, "Debug: View current scope")
      r.noremap({ "n", "v" }, "<leader>dh", dapui.eval, "Debug: Show hover")
      r.noremap(
        { "n", "v" },
        "<leader>dw",
        dapui.elements.watches.add,
        "Debug: Add to watch"
      )

      -- Auto open and cloase dupui on events
      dap.listeners.before.attach.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.launch.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        dapui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        dapui.close()
      end

      -- Close dap float window by pressing q
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "dap-float",
        callback = function()
          vim.api.nvim_buf_set_keymap(
            0,
            "n",
            "<Esc>",
            "<cmd>close!<CR>",
            { noremap = true, silent = true }
          )
        end,
      })

      -- Auto trigger completion in dap REPL
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "dap-repl",
        callback = function()
          require("dap.ext.autocompl").attach()
        end,
      })

      --  ──────────────────── dapview configurations ────────────────────
      local dapview = require("dap-view")

      dapview.setup({
        winbar = {
          -- You can add a "console" section to merge the terminal with the other views
          sections = {
            "watches",
            "scopes",
            "breakpoints",
            "repl",
            "exceptions",
            "threads",
          },
          -- Must be one of the sections declared above
          default_section = "scopes",
          -- Append hints with keymaps within the labels
          show_keymap_hints = false,
          separators = { "[", "]" },
        },
        windows = {
          size = 0.3,
          position = "right",
          terminal = { position = "below", size = 0.5 },
        },
        -- Bindings can be disabled by assigning to an empty table
        keymaps = {
          watches = {
            copy_value = "y",
          },
          base = {
            next_view = "<TAB>",
            prev_view = "<S-TAB>",
            help = "g?",
          },
        },
        switchbuf = require("utils.dap").latest_non_dapview_win,
        auto_toggle = true,
      })

      r.noremap("n", "<leader>dv", dapview.toggle, "Toggle dap-view")
      r.noremap({ "n", "v" }, "<leader>dh", dapview.hover, "Debug: Show Hover")
      r.noremap(
        { "n", "v" },
        "<leader>dw",
        dapview.add_expr,
        "Debug: Add to watch"
      )
      r.noremap(
        { "n", "v" },
        "<leader>dV",
        dapview.virtual_text_toggle,
        "Toggle virtual text"
      )

      -- Jump to specified view window
      r.noremap("n", "<leader>dtb", function()
        dapview.jump_to_view("breakpoints")
      end, "Jump to Breakpoint view")
      r.noremap("n", "<leader>dtw", function()
        dapview.jump_to_view("watches")
      end, "Jump to Watch list view")
      r.noremap("n", "<leader>dtr", function()
        dapview.jump_to_view("repl")
      end, "Jump to REPL view")
      r.noremap("n", "<leader>dtc", function()
        dapview.jump_to_view("console")
      end, "Jump to Console view")
      r.noremap("n", "<leader>dts", function()
        dapview.jump_to_view("scopes")
      end, "Jump to Scopes view")
      r.noremap("n", "<leader>dtf", function()
        dapview.jump_to_view("threads")
      end, "Jump to Threads view")

      local python_path = vim.fs.joinpath(
        vim.fn.stdpath("data"),
        "mason",
        "packages",
        "debugpy",
        "venv",
        "bin",
        "python"
      )
      require("dap-python").setup(python_path)
    end,
  },
  {
    "neolooong/whichpy.nvim",
    ft = "python",
    keys = {
      {
        "<leader>ci",
        "<cmd>WhichPy select<cr>",
        desc = "Select python interpreter",
      },
    },
    dependencies = {
      "mfussenegger/nvim-dap-python",
    },
    opts = {
      picker = {
        name = "snacks",
      },
      locator = {
        -- workspace = { search_pattern = ".*%.venv.*" },
        global = { enable = false },
        conda = { enable = false },
      },
    },
  },
  {
    "Weissle/persistent-breakpoints.nvim",
    event = "VeryLazy",
    opts = { load_breakpoints_event = "BufReadPost", always_reload = true },
  },
}
