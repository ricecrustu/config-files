---@param increment boolean
---@param g? boolean
local function dial(increment, g)
  local mode = vim.fn.mode(true)
  -- Use visual commands for VISUAL 'v', VISUAL LINE 'V' and VISUAL BLOCK '\22'
  local is_visual = mode == "v" or mode == "V" or mode == "\22"
  local func = (increment and "inc" or "dec")
    .. (g and "_g" or "_")
    .. (is_visual and "visual" or "normal")
  local group = vim.g.dials_by_ft[vim.bo.filetype] or "default"
  return require("dial.map")[func](group)
end

return {
  "monaqa/dial.nvim",
  -- stylua: ignore
  keys = {
    { "<C-a>", function() return dial(true) end, expr = true, desc = "Increment", mode = {"n", "v"} },
    { "<C-x>", function() return dial(false) end, expr = true, desc = "Decrement", mode = {"n", "v"} },
    { "g<C-a>", function() return dial(true, true) end, expr = true, desc = "Increment", mode = {"n", "x"} },
    { "g<C-x>", function() return dial(false, true) end, expr = true, desc = "Decrement", mode = {"n", "x"} },
  },
  config = function()
    local augend = require("dial.augend")
    -- if `word` true, it only matches strings with word boundary. firstDate wouldn't work for example
    -- if `cycle` false, nothing will happen when there are no further values in the elements list

    -- equal/inequal toggle
    local eq_ineq = augend.constant.new({
      elements = { "==", "!=" },
      word = false,
      cyclic = true,
    })

    -- logical operator
    local logical_alias = augend.constant.new({
      elements = { "&&", "||" },
      word = false,
      cyclic = true,
    })
    local and_or = augend.constant.new({
      elements = { "and", "or" },
      word = true,
      cyclic = true,
    })

    -- equal/inequal toggle for lua
    local eq_ineq_lua = augend.constant.new({
      elements = { "==", "~=" },
      word = false,
      cyclic = true,
    })

    -- greater/less equal/than toggle
    local ge_le = augend.constant.new({
      elements = { "<", "<=", ">", ">=" },
      word = false,
      cyclic = true,
    })

    -- markdown todo list toggle
    local md_todo = augend.constant.new({
      elements = { "- [ ]", "- [/]", "- [x]", "- [-]" },
      word = false,
      cyclic = true,
    })

    -- markdown list to todo
    local md_ls_td = augend.constant.new({
      elements = { "- ", "- [ ] " },
      word = false,
      cyclic = false,
    })

    -- f string toggle
    local fstring = augend.user.new({
      find = require("dial.augend.common").find_pattern(
        "[f]?[\"'][^\"']*[\"']"
      ),
      add = function(text, _, cursor)
        if text:match("^f['\"]") then
          text = text:sub(2) -- Remove 'f' prefix from f-string
        else
          text = "f" .. text -- Add 'f' prefix to make it an f-string
        end
        cursor = #text
        return { text = text, cursor = cursor }
      end,
    })

    local quotes = augend.paren.new({
      patterns = { { "'", "'" }, { '"', '"' }, { "`", "`" } },
      nested = false,
      escape_char = [[\]],
      cyclic = true,
    })

    local ordinal_numbers = augend.constant.new({
      elements = {
        "first",
        "second",
        "third",
        "fourth",
        "fifth",
        "sixth",
        "seventh",
        "eighth",
        "ninth",
        "tenth",
      },
      word = false,
      cyclic = true,
    })

    local months = augend.constant.new({
      elements = {
        "January",
        "February",
        "March",
        "April",
        "May",
        "June",
        "July",
        "August",
        "September",
        "October",
        "November",
        "December",
      },
      word = true,
      cyclic = true,
    })

    local opts = {
      dials_by_ft = {
        css = "css",
        json = "json",
        lua = "lua",
        markdown = "markdown",
        python = "python",
      },
      groups = {
        default = {
          augend.integer.alias.decimal, -- nonnegative decimal number (0, 1, 2, 3, ...)
          augend.integer.alias.decimal_int, -- nonnegative and negative decimal number
          augend.integer.alias.hex, -- nonnegative hex number  (0x01, 0x1a1f, etc.)
          augend.date.alias["%Y/%m/%d"], -- date (2022/02/19, etc.)
          augend.constant.alias.en_weekday, -- Mon, Tue, ..., Sat, Sun
          augend.constant.alias.en_weekday_full, -- Monday, Tuesday, ..., Saturday, Sunday
          augend.constant.alias.bool, -- boolean value (true <-> false)
          augend.constant.alias.Bool, -- boolean value (True <-> False)
          augend.date.alias["%m/%d/%Y"], -- date (02/19/2022, etc.)
          augend.date.alias["%Y-%m-%d"],
          augend.date.alias["%m/%d"],
          augend.date.alias["%H:%M"],
          -- ────────────────────── custom groups ───────────────────────
          ge_le,
          months,
          quotes,
          logical_alias,
          ordinal_numbers,
        },
        -- ───────────────────────── ft groups ──────────────────────────
        css = {
          augend.hexcolor.new({
            case = "lower",
          }),
          augend.hexcolor.new({
            case = "upper",
          }),
        },
        markdown = {
          md_todo,
          md_ls_td,
          augend.misc.alias.markdown_header,
        },
        json = {
          augend.semver.alias.semver, -- versioning (v1.1.2)
        },
        yaml = {
          augend.semver.alias.semver, -- versioning (v1.1.2)
        },
        toml = {
          augend.semver.alias.semver, -- versioning (v1.1.2)
        },
        lua = { and_or, eq_ineq_lua },
        python = { and_or, fstring },
      },
    }

    -- ───────────────────── ft exclude groups ──────────────────────
    local exclude = {
      lua = { eq_ineq },
    }

    -- copy defaults to each group
    for name, group in pairs(opts.groups) do
      if name ~= "default" then
        vim.list_extend(group, opts.groups.default)
      end

      for ft, ls in ipairs(exclude) do
        if ft ~= name then
          vim.list_extend(group, ls)
        end
      end
    end
    require("dial.config").augends:register_group(opts.groups)
    vim.g.dials_by_ft = opts.dials_by_ft
  end,
}
