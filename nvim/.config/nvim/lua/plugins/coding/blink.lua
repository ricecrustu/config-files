local idx_map = function()
  local keys = {}
  for i = 1, 9 do
    local rhs = {
      function(cmp)
        cmp.accept({ index = i })
      end,
    }
    keys["<A-" .. i .. ">"] = rhs
    keys["<A-k" .. i .. ">"] = rhs
  end
  return keys
end

return {
  {
    "micangl/cmp-vimtex",
    cond = not vim.g.vscode,
    ft = "tex",
    config = function()
      require("cmp_vimtex").setup({})
    end,
  },
  {
    "saghen/blink.compat",
    cond = not vim.g.vscode,
    version = "2.*",
    lazy = true,
    opts = {},
  },
  {
    "saghen/blink.cmp",
    cond = not vim.g.vscode,
    dependencies = {
      "saghen/blink.lib",
      "L3MON4D3/LuaSnip",
      "mayromr/blink-cmp-dap",
    },
    build = function()
      -- build the fuzzy matcher, optionally add a timeout to `pwait(timeout_ms)`
      -- you can use `gb` in `:Lazy` to rebuild the plugin as needed
      require("blink.cmp").build():pwait()
    end,
    opts = {
      appearance = { nerd_font_variant = "mono" },
      signature = { enabled = false },

      keymap = vim.tbl_extend("force", {
        preset = "default",
        ["<Tab>"] = false,
        ["<S-Tab>"] = false,
        ["<C-h>"] = { "cancel", "fallback" },
        ["<C-j>"] = { "snippet_backward", "fallback" },
        ["<C-l>"] = { "snippet_forward", "fallback" },
        ["<C-k>"] = {
          function()
            if require("luasnip").expandable() then
              require("luasnip").expand()
              return true
            end
          end,
          "fallback",
        },
        ["<C-e>"] = {
          function(cmp)
            if cmp.snippet_active() and require("luasnip").choice_active() then
              cmp.hide()
              require("luasnip.extras.select_choice")()
              return true
            end
          end,
          "fallback",
        },
        ["<C-o>"] = {
          function(cmp)
            if cmp.snippet_active() and require("luasnip").choice_active() then
              require("luasnip").change_choice(1)
              return true
            end
          end,
          "fallback",
        },
        ["<C-u>"] = {
          function(cmp)
            if cmp.snippet_active() and require("luasnip").choice_active() then
              require("luasnip").change_choice(-1)
              return true
            end
          end,
          "fallback",
        },
        ["<C-t>"] = {
          function(cmp)
            if cmp.snippet_active() then
              require("utils.luasnip").dynamic_node_external_update(1)
              return true
            end
          end,
          "fallback",
        },
        ["<C-g>"] = {
          function(cmp)
            if cmp.snippet_active() then
              require("utils.luasnip").dynamic_node_external_update(2)
              return true
            end
          end,
          "fallback",
        },
      }, idx_map()),

      completion = {
        -- By default, you may press `<c-space>` to show the documentation.
        documentation = { auto_show = false, window = { border = "rounded" } },
        list = {
          selection = { preselect = false },
        },
        menu = {
          scrollbar = false,
          -- add left/right visual paddings
          border = { "", " ", "", "", "", " ", "", "" },
          draw = {
            padding = 2,
            columns = {
              { "item_idx" },
              { "kind_icon" },
              { "label", "label_description", gap = 1 },
            },
            components = {
              item_idx = {
                text = function(ctx)
                  return ctx.idx >= 10 and "- " or tostring(ctx.idx) .. ""
                end,
                highlight = "BlinkCmpItemIdx",
              },
              kind_icon = {
                text = function(ctx)
                  local kind_icon, _, _ =
                    require("mini.icons").get("lsp", ctx.kind)
                  return kind_icon
                end,
                -- (optional) use highlights from mini.icons
                highlight = function(ctx)
                  local _, hl, _ = require("mini.icons").get("lsp", ctx.kind)
                  return hl
                end,
              },
              kind = {
                -- (optional) use highlights from mini.icons
                highlight = function(ctx)
                  local _, hl, _ = require("mini.icons").get("lsp", ctx.kind)
                  return hl
                end,
              },
              label = { width = { fill = true, min = 18 } },
              label_description = {
                width = { max = 30 },
                text = function(ctx)
                  if ctx.label_description == "" then
                    return ctx.source_name
                  end
                  return ctx.label_description
                end,
                highlight = "BlinkCmpLabelDescription",
              },
            },
          },
        },
      },

      snippets = { preset = "luasnip" },
      fuzzy = { implementation = "prefer_rust_with_warning" },

      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        per_filetype = {
          ["dap-repl"] = { inherit_defaults = false, "dap", "buffer" },
          tex = {
            inherit_defaults = false,
            "lsp",
            "snippets",
            "vimtex",
            "path",
            "buffer",
          },
        },
        providers = {
          snippets = { name = "LuaSnip" },
          dap = { name = "Dap", module = "blink-cmp-dap" },
          vimtex = {
            name = "vimtex",
            module = "blink.compat.source",
            score_offset = -3,
          },
        },
      },

      cmdline = {
        keymap = { preset = "inherit" },
        completion = { menu = { auto_show = true } },
      },
    },
  },
}
