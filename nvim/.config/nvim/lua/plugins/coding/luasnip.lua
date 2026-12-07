return {
  "L3MON4D3/LuaSnip",
  version = "v2.*",
  build = "make install_jsregexp",
  event = { "BufReadPre", "BufNewFile", "BufWritePre" },
  config = function()
    local types = require("luasnip.util.types")
    local r = require("utils.remaps")

    require("luasnip").setup({
      history = true,
      update_events = { "TextChanged", "TextChangedI" },
      delete_check_events = "TextChanged",

      enable_autosnippets = true,
      cut_selection_keys = "<Tab>",

      ext_opts = {
        [types.choiceNode] = {
          active = { virt_text = { { "", "LuasnipChoiceVirt" } } },
        },
        [types.insertNode] = {
          active = { virt_text = { { "", "LuasnipInsertVirt" } } },
        },
      },
    })
    require("luasnip.loaders.from_lua").lazy_load({
      paths = "~/.config/nvim/LuaSnip/",
    })

    r.noremap(
      "n",
      "<localleader>S",
      "<cmd>source ~/.config/nvim/lua/plugins/coding/luasnip.lua<CR>",
      "Source LuaSnip config"
    )
  end,
}
