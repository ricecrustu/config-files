local ut = require("utils.luasnip")

--          ╭─────────────────────────────────────────────────────────╮
--          │                    For lua snippets                     │
--          ╰─────────────────────────────────────────────────────────╯
local function lua_as()
  local nodes = fmt(
    [[
    s({{
      trig = ";{trig_name}",
      snippetType = "{stype}",
      trigEngine = "{engine}",
      wordTrig = {is_word},
      desc = "{desc}",
    }}, {node}),
    ]],
    {
      trig_name = i(1, trigger),
      stype = c(2, {
        t("autosnippet"),
        t("snippet"),
      }),
      engine = c(3, {
        t("plain"),
        t("pattern"),
      }),
      is_word = c(4, {
        t("true"),
        t("false"),
      }),
      desc = i(5),
      node = ut.rc(6, {
        sn(nil, { t("d(1, "), i(1, "snippet node"), t(", {})") }),
        sn(nil, { t("{"), i(1, "description"), t("}") }),
      }),
    }
  )
  return sn(nil, nodes)
end

return {
  s({
    trig = ";sn",
    snippetType = "autosnippet",
    trigEngine = "plain",
    desc = "LuaSnip dynamic node",
  }, d(1, lua_as, {})),
}
