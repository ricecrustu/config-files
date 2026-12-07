local ut = require("utils.luasnip")

--          ╭─────────────────────────────────────────────────────────╮
--          │                  For Markdown snippets                  │
--          ╰─────────────────────────────────────────────────────────╯

local function tbl_header(item, nodes)
  if item > 1 then
    table.insert(nodes, t({ "", "- " }))
  else
    table.insert(nodes, t("- "))
  end
  return nodes
end

local function tbl_insert(item, nodes, opts)
  table.insert(nodes, r(item, "item" .. item, i(1, "item" .. item, opts)))
  return nodes
end

local function md_indent_list(_, snip)
  local indent_level = tonumber(snip.snippet.captures[1]) or 1
  local indent = string.rep("   ", indent_level)
  return sn(nil, { t(indent .. "- "), i(1) })
end

local function md_td()
  return { t(" "), t("/"), t("x"), t("-") }
end

local function md_tbl(_, snip)
  local rows = tonumber(snip.snippet.captures[1]) or 1
  local cols = tonumber(snip.snippet.captures[2]) or 1
  local nodes = {}
  local ins_indx = 1

  for j = 1, rows do
    table.insert(nodes, t(" | "))
    table.insert(nodes, r(ins_indx, tostring(j) .. "x1", i(1)))
    ins_indx = ins_indx + 1
    for k = 2, cols do
      table.insert(nodes, t(" | "))
      table.insert(nodes, r(ins_indx, tostring(j) .. "x" .. tostring(k), i(1)))
      ins_indx = ins_indx + 1
    end
    table.insert(nodes, t({ "|", "" }))
    if j == 1 and rows > 1 then
      table.insert(nodes, t(string.rep("|---", cols)))
      table.insert(nodes, t({ "|", "" }))
    end
  end
  -- fix last node.
  nodes[#nodes] = t("|")
  return sn(nil, nodes)
end

--          ╭─────────────────────────────────────────────────────────╮
--          │                    markdown snippets                    │
--          ╰─────────────────────────────────────────────────────────╯
return {
  s({
    trig = "tbl(%d+)x(%d+)",
    snippetType = "autosnippet",
    trigEngine = "pattern",
    desc = "markdown table",
  }, { d(1, md_tbl) }),
  s(
    { trig = ";td", snippetType = "autosnippet", desc = "markdown todo" },
    { t("- ["), ut.rc(1, md_td()), t("] "), i(2) }
  ),
  s(
    { trig = ";co", snippetType = "autosnippet", desc = "markdown callout" },
    fmt(
      [[
        > [!{}] {}
        >
        > {}
      ]],
      { i(1), i(2), i(3) }
    )
  ),
  s(
    { trig = "tbf", snippetType = "autosnippet", desc = "bold text" },
    fmta("**<>**", { d(1, ut.visualSelectionOrInsert) })
  ),
  s(
    { trig = "thl", snippetType = "autosnippet", desc = "highlighted text" },
    fmta("==<>==", { d(1, ut.visualSelectionOrInsert) })
  ),
  s({ trig = ";ls", snippetType = "autosnippet", desc = "markdown list" }, {
    -- no argnodes ({}) => only regenerates when we ask it to, via the keymaps.
    d(
      1,
      ut.endless_items(true, tbl_header, tbl_insert),
      {},
      { user_args = { ut.add_item, ut.remove_item } }
    ),
  }),
  s({
    trig = "ls(%d)",
    snippetType = "autosnippet",
    trigEngine = "pattern",
    desc = "markdown list",
  }, {
    d(1, md_indent_list),
  }),
  s({
    trig = "href",
    snippetType = "snippet",
    desc = "href with placeholders to remind you of the order",
  }, fmta("[<>](<>)", { i(1, "display name"), i(2, "url") })),
  s(
    { trig = "img", snippetType = "snippet", desc = "insert image" },
    fmta("![[<>]]", { i(1, "image_path") })
  ),
  s(
    { trig = "doc", snippetType = "snippet", desc = "insert document" },
    fmta("[[<>]]", { i(1, "doc_path") })
  ),
  s(
    { trig = ";cb", snippetType = "autosnippet", desc = "markdown code block" },
    fmta(
      [[
        ```<>
          <>
        ```
      ]],
      { i(1), d(2, ut.visualSelectionOrInsert) }
    )
  ),

  -- ────────────────────────── markdown math ───────────────────────────
  s({
    trig = ";mt",
    snippetType = "autosnippet",
    desc = "math text",
    wordTrig = false,
  }, fmta("\\text{<>}", { d(1, ut.visualSelectionOrInsert) })),
  s({
    trig = "\\ap",
    snippetType = "snippet",
    desc = "approximate",
    wordTrig = false,
  }, { t("\\approx") }),
  s({
    trig = "frac",
    snippetType = "snippet",
    desc = "fraction",
    wordTrig = false,
  }, { t("\\frac{"), i(1), t("}{"), i(2), t("}") }),
  s({
    trig = "sqrt",
    snippetType = "snippet",
    desc = "square root",
    wordTrig = false,
  }, {
    ut.rc(1, {
      sn(nil, { t("\\sqrt{"), i(1), t("}") }),
      sn(nil, { t("\\sqrt["), i(1), t("]{"), i(2), t("}") }),
    }),
  }),
}
