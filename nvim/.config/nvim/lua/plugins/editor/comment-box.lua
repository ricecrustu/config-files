return {
  dir = "~/.config/nvim/local_plugins/comment-box.nvim",
  event = { "BufReadPost", "BufNewFile", "BufWritePre", "VeryLazy" },
  config = function()
    local r = require("utils.remaps")
    r.add_to_wk({ lhs = "<leader>cb", group = "CommentBox" })
    r.add_to_wk({ lhs = "<leader>cl", group = "CommentLine" })
    r.noremap(
      { "n", "v" },
      "<leader>cbc",
      "<Cmd>CBccbox<CR>",
      "Centered Box Title Comment"
    )
    r.noremap(
      { "n", "v" },
      "<leader>cbC",
      "<Cmd>CBlcbox<CR>",
      "Left-Centered Box Comment"
    )
    r.noremap(
      { "n", "v" },
      "<leader>cba",
      "<Cmd>CBcabox<CR>",
      "Centered-Adapted Box Comment"
    )
    r.noremap(
      { "n", "v" },
      "<leader>cbA",
      "<Cmd>CBlabox<CR>",
      "Left-Adapted Box Comment"
    )
    r.noremap(
      { "n", "v" },
      "<leader>clc",
      "<Cmd>CBccline<CR>",
      "Centered Line Title Comment"
    )
    r.noremap(
      { "n", "v" },
      "<leader>clC",
      "<Cmd>CBclline<CR>",
      "Left-Centered Line Comment"
    )
    r.noremap(
      { "n", "v" },
      "<leader>cll",
      "<Cmd>CBlcline<CR>",
      "Centered-Left Line Comment"
    )
    r.noremap(
      { "n", "v" },
      "<leader>clL",
      "<Cmd>CBllline<CR>",
      "Left-Left Line Comment"
    )
    r.noremap(
      { "n", "v" },
      "<leader>cld",
      "<Cmd>CBccline13<CR>",
      "Double line Title Comment"
    )
    r.noremap({ "n", "v" }, "<Leader>cbd", "<Cmd>CBd<CR>", "Delete Comment Box")
    r.noremap(
      { "n", "v" },
      "<Leader>cls",
      "<Cmd>CBline<CR>",
      "Simple separation line"
    )
    r.noremap(
      { "n", "v" },
      "<Leader>cby",
      "<Cmd>CBy<CR>",
      "Yank the comment content"
    )

    r.noremap({ "n", "v" }, "<leader>cbb", function()
      local input = vim.fn.input("Format: [l|r|c][l|r|c][n] (e.g., lr5)")
      if input then
        local char1, char2, num = string.match(input, "^([lrc])([lrc])(%d*)$")
        if char1 and char2 then
          local num_part = num ~= "" and num or ""
          vim.cmd(string.format("CB%s%sbox%s", char1, char2, num_part))
        else
          vim.notify(
            "Invalid format! Use: [l|r|c][l|r|c][n] (e.g., lr5)",
            vim.log.levels.ERROR
          )
        end
      end
    end, "Box Title Comment with config")

    r.noremap({ "n", "v" }, "<leader>cbB", function()
      local input = vim.fn.input("Format: [l|r|c][l|r|c][n] (e.g., lr5)")
      if input then
        local char1, char2, num = string.match(input, "^([lrc])([lrc])(%d*)$")
        if char1 and char2 then
          local num_part = num ~= "" and num or ""
          vim.cmd(string.format("CB%s%sline%s", char1, char2, num_part))
        else
          vim.notify(
            "Invalid format! Use: [l|r|c][l|r|c][n] (e.g., lr5)",
            vim.log.levels.ERROR
          )
        end
      end
    end, "Line Title Comment with config")
  end,
  opts = {
    comment_style = "auto",
  },
}
