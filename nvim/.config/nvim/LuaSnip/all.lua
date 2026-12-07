--          ╭─────────────────────────────────────────────────────────╮
--          │                 Todo Comments settings                  │
--          ╰─────────────────────────────────────────────────────────╯
_G.luasnip = {}
_G.luasnip.vars = {
  username = "sichangtu",
  email = "sichang.tu@emory.edu",
  github = "https://github.com/SichangTu",
  real_name = "Sichang Tu",
}

local cstring_by_ft = {
  default = { "#", "" },
  lua = { "--", "" },
  tex = { "%", "" }, -- also for TeX
  markdown = { "<!--", "-->" },
}

--- Options for marks to be used in a TODO comment
local marks = {
  {
    name = "empty",
    build = function()
      return t("")
    end,
  },
  {
    name = "signature",
    build = function()
      return fmt("<{}>", i(1, _G.luasnip.vars.username))
    end,
  },
  {
    name = "signature_with_email",
    build = function()
      return fmt(
        "<{}{}>",
        { i(1, _G.luasnip.vars.username), i(2, " " .. _G.luasnip.vars.email) }
      )
    end,
  },
  {
    name = "date",
    build = function()
      return fmt("<{}>", i(1, os.date("%d-%m-%y")))
    end,
  },
  {
    name = "date_signature",
    build = function()
      return fmt(
        "<{}{}>",
        { i(1, os.date("%d-%m-%y")), i(2, ", " .. _G.luasnip.vars.username) }
      )
    end,
  },
  {
    name = "date_signature_with_email",
    build = function()
      return fmt("<{}{}{}>", {
        i(1, os.date("%d-%m-%y")),
        i(2, ", " .. _G.luasnip.vars.username),
        i(3, " " .. _G.luasnip.vars.email),
      })
    end,
  },
}

local function todo_snippet_nodes(aliases)
  local ft = vim.bo.filetype
  local cstring = cstring_by_ft[ft] or cstring_by_ft["default"]
  local aliases_nodes = vim.tbl_map(function(alias)
    return i(nil, alias) -- generate choices for [name-of-comment]
  end, aliases)
  local sigmark_nodes = {} -- choices for [comment-mark]
  for _, mark in ipairs(marks) do
    table.insert(sigmark_nodes, mark.build())
  end
  -- format them into the actual snippet
  local alias_c = (#aliases > 1) and c(1, aliases_nodes) or i(1, aliases[1])
  local comment_node = fmta("<> <>: <> <> <>", {
    t(cstring[1]),
    alias_c, -- [name-of-comment]
    i(2), -- {comment-text}
    c(3, sigmark_nodes), -- [comment-mark]
    t(cstring[2]),
  })
  return comment_node
end

--- Generate a TODO comment snippet with an automatic description and docstring
local function todo_snippet(context, _, _, user_args)
  local aliases = type(user_args) == "string" and { user_args } or user_args -- if we do not have aliases, be smart about the function parameters
  return sn(nil, todo_snippet_nodes(aliases))
end

return {
  --          ╭───────────────────────────────────────────────────────╮
  --          │                    common snippets                    │
  --          ╰───────────────────────────────────────────────────────╯
  s({ trig = ";ra", snippetType = "autosnippet" }, { t("-> ") }),
  s({ trig = ";la", snippetType = "autosnippet" }, { t("<- ") }),
  --          ╭─────────────────────────────────────────────────────────╮
  --          │                    For todo-comments                    │
  --          ╰─────────────────────────────────────────────────────────╯
  s(
    { trig = ";todo", snippetType = "autosnippet" },
    { d(1, todo_snippet, {}, { user_args = { "TODO" } }) }
  ),
  s({ trig = ";fix", snippetType = "autosnippet" }, {
    d(
      1,
      todo_snippet,
      {},
      { user_args = { { "FIX", "BUG", "ISSUE", "FIXIT" } } }
    ),
  }),
  s(
    { trig = ";hack", snippetType = "autosnippet" },
    { d(1, todo_snippet, {}, { user_args = { { "HACK" } } }) }
  ),
  s(
    { trig = ";warn", snippetType = "autosnippet" },
    { d(1, todo_snippet, {}, { user_args = { { "WARN", "WARNING", "XXX" } } }) }
  ),
  s({ trig = ";perf", snippetType = "autosnippet" }, {
    d(
      1,
      todo_snippet,
      {},
      { user_args = { { "PERF", "PERFORMANCE", "OPTIM", "OPTIMIZE" } } }
    ),
  }),
  s(
    { trig = ";note", snippetType = "autosnippet" },
    { d(1, todo_snippet, {}, { user_args = { { "NOTE", "INFO", "IDEA" } } }) }
  ),

  --          ╭─────────────────────────────────────────────────────────╮
  --          │                       for testing                       │
  --          ╰─────────────────────────────────────────────────────────╯
  s({ trig = ";trig" }, {
    t("text: "),
    i(1),
    t({ "", "copy: " }),
    d(2, function(args)
      -- the returned snippetNode doesn't need a position; it's inserted
      -- "inside" the dynamicNode.
      return sn(nil, {
        -- jump-indices are local to each snippetNode, so restart at 1.
        i(1, args[1]),
      })
    end, { 1 }),
  }),
}
