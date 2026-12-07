return {
  "obsidian-nvim/obsidian.nvim",
  cond = not vim.g.vscode,
  enabled = true, -- Set to false to disable this plugin
  version = "*", -- recommended, use latest release instead of latest commit
  lazy = true,
  event = {
    -- If you want to use the home shortcut '~' here you need to call 'vim.fn.expand'.
    -- E.g. "BufReadPre " .. vim.fn.expand "~" .. "/my-vault/*.md"
    -- refer to `:h file-pattern` for more examples
    "BufReadPre " .. vim.fn.expand("~") .. "/Documents/Obsidian/*.md",
    "BufNewFile " .. vim.fn.expand("~") .. "/Documents/Obsidian/*.md",
  },
  opts = {
    legacy_commands = false,
    ui = { enable = false },
    picker = { name = "snacks.picker" },
    templates = { folder = "templates" },
    workspaces = {
      {
        name = "work",
        path = "~/Documents/Obsidian/obsidian_work/",
      },
      {
        name = "personal",
        path = "~/Documents/Obsidian/obsidian_personal/",
      },
    },
    daily_notes = {
      -- Optional, if you keep daily notes in a separate directory.
      folder = "Daily",
      -- Optional, if you want to change the date format for the ID of daily notes.
      date_format = "%Y/%B/%y-%m-%d",
      -- Optional, if you want to change the date format of the default alias of daily notes.
      -- alias_format = "%B %-d, %Y",
      default_tags = { "daily-notes" },
      -- Optional, if you want to automatically insert a template from your template directory like 'daily.md'
      template = "daily_template.md",
    },
    sync = {
      enabled = true,
      trigger = "on_write",
      device_name = "nvim",
      configs = {},
    },
    footer = { separator = string.rep("_", 80) },
  },
}
-- vim.api.nvim_create_autocmd("User", {
-- pattern = "ObsidianNoteEnter",
-- callback = function(ev)
--   -- Fires only when obsidian is loaded AND ev.buf is a note in a vault.
--
--   -- Optional: restrict to ONE specific vault (you have work + personal):
--   -- if Obsidian.workspace.name ~= "work" then return end
--
--   local function map(lhs, rhs, desc)
--     vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
--   end
--
--   map("<leader>oo", "<cmd>Obsidian open<cr>",        "Obsidian: open in app")
--   map("<leader>ob", "<cmd>Obsidian backlinks<cr>",   "Obsidian: backlinks")
--   map("<leader>ot", "<cmd>Obsidian tags<cr>",        "Obsidian: tags")
--   map("<leader>ol", "<cmd>Obsidian links<cr>",       "Obsidian: links")
--   map("<leader>on", "<cmd>Obsidian new<cr>",         "Obsidian: new note")
-- end,
-- })
