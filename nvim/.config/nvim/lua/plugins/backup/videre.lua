return {
  "Owen-Dechow/videre.nvim",
  keys = {
    {
      "<leader>tg",
      "<cmd>Videre<cr>",
      ft = { "json", "yaml", "toml" },
      desc = "Toggle Videre graph view",
    },
  },
  dependencies = {
    "Owen-Dechow/graph_view_yaml_parser", -- Optional: add YAML support
    "Owen-Dechow/graph_view_toml_parser", -- Optional: add TOML support
  },
  opts = {
    box_style = "rounded",
    editor_type = "floating",
  },
}
