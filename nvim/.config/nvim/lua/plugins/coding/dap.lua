return {
  {
    "mfussenegger/nvim-dap",
    cond = not vim.g.vscode,
    event = "VeryLazy",
    dependencies = {
      -- Creates a beautiful debugger UI
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",

      -- Installs the debug adapters for you
      "williamboman/mason.nvim",
      "jay-babu/mason-nvim-dap.nvim",

      -- Add your own debuggers here
      { "mfussenegger/nvim-dap-python", event = "VeryLazy" },
    },
    config = function()
      local r = require("utils.remaps")

      --  ───────────────────── mason-nvim-dap setup ─────────────────────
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
          "python",
        },
      })

      --  ──────────────────── dap-python path config ────────────────────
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

      --  ─────────────────── nvim-dap configurations ────────────────────
      local dap = require("dap")
      table.insert(dap.configurations.python, 1, {
        type = "python",
        request = "launch",
        name = "Launch file from workspace",
        program = "${file}",
        cwd = "${workspaceFolder}",
        console = "integratedTerminal",
        stopOnEntry = false,
      })

      -- nvim-dap's own jump (fires when the debugger stops/steps) needs a window
      -- that isn't a dap-view / winfixbuf one, else it errors with E1513.
      dap.defaults.fallback.switchbuf = require("utils.dap").dap_jump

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

      -- Basic debugging keymaps, feel free to change to your liking!
      r.noremap("n", "<leader>dd", dap.continue, "Debug: Start/Continue")
      r.noremap("n", "<F5>", dap.continue, "Debug: Start/Continue")
      r.noremap("n", "<F10>", dap.step_over, "Debug: Step Over")
      r.noremap("n", "<F11>", dap.step_into, "Debug: Step Into")
      r.noremap("n", "<F12>", dap.step_out, "Debug: Step Out")
      r.noremap("n", "<leader>dP", dap.pause, "Debug: Pause")
      r.noremap("n", "<leader>dx", dap.terminate, "Debug: Terminate")
      r.noremap("n", "<leader>dr", dap.run, "Debug: Run")
      r.noremap("n", "<leader>dR", dap.restart, "Debug: Restart")

      --  ──────────────── persistent-breakpoints keymaps ────────────────
      r.noremap("n", "<F9>", function()
        require("persistent-breakpoints.api").toggle_breakpoint()
      end, "Debug: Toggle Breakpoint")
      r.noremap("n", "<leader>db", function()
        require("persistent-breakpoints.api").set_conditional_breakpoint()
      end, "Debug: Set conditional Breakpoint")

      -- ──────────────────────── dap-ui configs ────────────────────────
      local dapui = require("dapui")
      dapui.setup({
        floating = { border = "rounded", max_height = 0.6, max_width = 0.8 },
        layouts = {
          {
            elements = {
              { id = "scopes", size = 0.25 },
              { id = "breakpoints", size = 0.25 },
              { id = "stacks", size = 0.25 },
              { id = "watches", size = 0.25 },
            },
            position = "right",
            size = 40,
          },
          {
            elements = {
              { id = "console", size = 0.5 },
              { id = "repl", size = 0.5 },
            },
            position = "bottom",
            size = 12,
          },
        },
      })

      r.noremap("n", "<a-u>", dapui.toggle, "Debug: Toggle dap-ui")
      r.noremap("n", "<a-S>", function()
        dapui.float_element("stacks", { enter = true, position = "center" })
      end, "Debug: View frames and stack in floating window")
      r.noremap("n", "<a-s>", function()
        dapui.float_element(
          "scopes",
          { eight = 30, enter = true, position = "center" }
        )
      end, "Debug: View scopes in floating window")
      r.noremap({ "n", "v" }, "<a-e>", function()
        dapui.eval(nil, { enter = true })
      end, "Debug: Evaluate expression")
      r.noremap(
        { "n", "v" },
        "<a-w>",
        dapui.elements.watches.add,
        "Debug: Add to watch"
      )

      -- ──────── -jump to the window of specified dapui element ────────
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
      r.noremap("n", "<a-v>s", function()
        jump_to_element("dapui_scopes")
      end, "Debug: Foucus on scopes window")
      r.noremap("n", "<a-v>w", function()
        jump_to_element("dapui_watches")
      end, "Debug: Foucus on watches window")
      r.noremap("n", "<a-v>b", function()
        jump_to_element("dapui_breakpoints")
      end, "Debug: Foucus on breakpoints window")
      r.noremap("n", "<a-v>f", function()
        jump_to_element("dapui_stacks")
      end, "Debug: Foucus on stacks window")
      r.noremap("n", "<a-v>c", function()
        jump_to_element("dapui_console")
      end, "Debug: Foucus on console window")
      r.noremap("n", "<a-v>r", function()
        jump_to_element("dap-repl")
      end, "Debug: Foucus on repl window")

      -- ───────────── Auto open and cloase dupui on events ─────────────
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
    end,
  },
  {
    "neolooong/whichpy.nvim",
    cond = not vim.g.vscode,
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
    cond = not vim.g.vscode,
    event = "VeryLazy",
    dependencies = { "mfussenegger/nvim-dap" },
    opts = { load_breakpoints_event = "BufReadPost", always_reload = true },
  },
}
