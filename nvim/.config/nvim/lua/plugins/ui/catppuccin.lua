return {
  "catppuccin/nvim",
  cond = not vim.g.vscode,
  name = "catppuccin",
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      flavour = "mocha",
      transparent_background = true,
      auto_integrations = true,
      float = { transparent = true },
      custom_highlights = function(colors)
        return {
          -- ──────────────── dapui debug stop point bg ─────────────────
          debugPC = { bg = colors.mantle }, -- breakpoint bg in dap session
          -- ────────────────────── snacks math fg ──────────────────────
          SnacksImageMath = { bg = colors.surface0, fg = colors.text },
          -- ─────────────── blink completion menu index ────────────────
          BlinkCmpItemIdx = { fg = colors.surface1 },
          -- ──────────────── markview checkbox checked ─────────────────
          CheckboxStrike = {
            cterm = { strikethrough = true },
            fg = colors.green,
            strikethrough = true,
          },
          -- ────────────────── markview text emphasis ──────────────────
          ["@markup.italic"] = {
            cterm = { italic = true },
            fg = colors.peach,
            italic = true,
          },
          -- ────────────────── luasnip node virt text ──────────────────
          LuasnipChoiceVirt = { fg = colors.peach, bg = "#2A2B3C" },
          LuasnipInsertVirt = { fg = colors.blue, bg = "#2A2B3C" },
        }
      end,
    })
    vim.cmd.colorscheme("catppuccin")
  end,
}
