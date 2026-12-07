return {
  "folke/sidekick.nvim",
  cond = not vim.g.vscode,
  opts = {
    -- add any options here
    cli = {
      win = {
        layout = "left",
        float = { width = 0.8, height = 0.8, border = "rounded" },
        keys = {
          toggle_layout = {
            "<C-w>f",
            function(terminal)
              terminal:hide()
              terminal.opts.layout = terminal.opts.layout == "float" and "left"
                or "float"
              terminal:focus()
            end,
            mode = { "n", "t" },
            desc = "Toggle Sidekick float/left layout",
          },
        },
      },
      mux = { enabled = true, create = "split", split = { size = 88 } },
    },
  },
  keys = {
    {
      "<tab>",
      function()
        -- if there is a next edit, jump to it, otherwise apply it if any
        if not require("sidekick").nes_jump_or_apply() then
          return "<Tab>" -- fallback to normal tab
        end
      end,
      expr = true,
      desc = "Goto/Apply Next Edit Suggestion",
    },
    {
      "<c-.>",
      function()
        require("sidekick.cli").toggle()
      end,
      desc = "Sidekick Toggle CLI",
      mode = { "n", "t", "i", "x" },
    },
    {
      "<leader>an",
      function()
        require("sidekick.nes").toggle()
      end,
      desc = "Sidekick NES Toggle",
    },
    {
      "<leader>au",
      function()
        require("sidekick.nes").update()
      end,
      desc = "Sidekick NES Update",
    },
    {
      "<leader>as",
      function()
        -- require("sidekick.cli").select()
        -- Or to select only installed tools:
        require("sidekick.cli").select({ filter = { installed = true } })
      end,
      desc = "Select CLI",
    },
    {
      "<leader>ad",
      function()
        require("sidekick.cli").close()
      end,
      desc = "Detach a CLI Session",
    },
    {
      "<leader>at",
      function()
        require("sidekick.cli").send({ msg = "{this}" })
      end,
      mode = { "x", "n" },
      desc = "Send This",
    },
    {
      "<leader>af",
      function()
        require("sidekick.cli").send({ msg = "{file}" })
      end,
      desc = "Send File",
    },
    {
      "<leader>av",
      function()
        require("sidekick.cli").send({ msg = "{selection}" })
      end,
      mode = { "x" },
      desc = "Send Visual Selection",
    },
    {
      "<leader>ap",
      function()
        require("sidekick.cli").prompt()
      end,
      mode = { "n", "x" },
      desc = "Sidekick Select Prompt",
    },
    -- Example of a keybinding to open Claude directly
    {
      "<leader>ag",
      function()
        require("sidekick.cli").toggle({ name = "codex", focus = true })
      end,
      desc = "Sidekick Toggle codex",
    },
    {
      "<leader>ac",
      function()
        require("sidekick.cli").toggle({ name = "claude", focus = true })
      end,
      desc = "Sidekick Toggle Claude code",
    },
  },
}
