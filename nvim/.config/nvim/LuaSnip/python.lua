local ut = require("utils.luasnip")

--          ╭─────────────────────────────────────────────────────────╮
--          │                 python snippet helpers                  │
--          ╰─────────────────────────────────────────────────────────╯

-- ──────────────────────── common choice nodes ─────────────────────────
-- Return FRESH node tables on each call. A LuaSnip node object may only occupy
-- one position, so sharing the same t() instances across several choice nodes
-- (or across re-expansions) corrupts extmarks -> "invalid extmarks" errors.

-- ── log levels ────────────────────────────────────────────────────────
local log_levels = {
  "info",
  "debug",
  "warning",
  "error",
  "critical",
}

local function get_log_levels()
  local nodes = {}
  for _, name in ipairs(log_levels) do
    table.insert(nodes, t(name))
  end
  return nodes
end

local function get_log_LEVELS()
  local nodes = {}
  for _, name in ipairs(log_levels) do
    table.insert(nodes, t("logging." .. name:upper()))
  end
  return nodes
end

local function boolean_choice(pos)
  return c(pos, { t("True"), t("False") })
end

-- ── error types ───────────────────────────────────────────────────────
local errors = {
  "ValueError",
  "TypeError",
  "KeyError",
  "IndexError",
  "AttributeError",
  "FileNotFoundError",
  "ModuleNotFoundError",
  "ImportError",
  "RuntimeError",
}

local function get_err_types()
  local nodes = {}
  for _, name in ipairs(errors) do
    table.insert(nodes, t(name))
  end
  return nodes
end

-- ── (f)string ─────────────────────────────────────────────────────────
local function py_string()
  return {
    { t('f"'), r(1, "user_text"), t('"') },
    { t('"'), r(1, "user_text"), t('"') },
  }
end

--  ───────────────────────── python class init ──────────────────────────
-- see latex infinite list for the idea. Allows to keep adding arguments via choice nodes.
local function py_init()
  return sn(nil, c(1, { t(""), sn(1, { t(", "), i(1), d(2, py_init) }) }))
end

-- splits the string of the comma separated argument list into the arguments
-- and returns the text-/insert- or restore-nodes
local function to_init_assign(args)
  local tab = {}
  local a = args[1][1]
  if #a == 0 then
    table.insert(tab, t({ "", "\tpass" }))
  else
    local cnt = 1
    for e in string.gmatch(a, " ?([^,]*) ?") do
      if #e > 0 then
        table.insert(tab, t({ "", "\tself." }))
        -- use a restore-node to be able to keep the possibly changed attribute name
        -- (otherwise this function would always restore the default, even if the user
        -- changed the name)
        table.insert(tab, r(cnt, tostring(cnt), i(nil, e)))
        table.insert(tab, t(" = "))
        table.insert(tab, t(e))
        cnt = cnt + 1
      end
    end
  end
  return sn(nil, tab)
end

--  ───────────────────────── python match case ──────────────────────────
local function match_case(_, snip)
  local n = tonumber(snip.captures[1]) or 1
  local nodes, idx = {}, 2

  -- header: match <expr>:
  table.insert(nodes, t("match "))
  table.insert(nodes, i(1, "expr"))
  table.insert(nodes, t({ ":", "" }))

  -- N cases
  for k = 1, n do
    table.insert(nodes, t("    case "))
    table.insert(nodes, i(idx, ("val%d"):format(k)))
    idx = idx + 1
    table.insert(nodes, t({ ":", "        " }))
    table.insert(nodes, i(idx, "pass"))
    idx = idx + 1
    table.insert(nodes, t({ "", "" }))
  end

  -- default case
  table.insert(nodes, t("    case _:"))
  table.insert(nodes, t({ "", "        " }))
  table.insert(nodes, i(idx, "pass"))

  return sn(nil, nodes)
end

--  ──────────────────── python endless function args ────────────────────

local function arg_comma(item, nodes)
  if item > 1 then
    table.insert(nodes, t(", "))
  end
  return nodes
end

local function arg_insert(item, nodes, opts, extra_args)
  local no_quote = extra_args and extra_args.no_quote
  if no_quote then
    table.insert(nodes, r(item, "arg" .. item, i(1, "arg" .. item, opts)))
  else
    table.insert(
      nodes,
      r(item, "arg" .. item, { t('"'), i(1, "arg" .. item, opts), t('"') })
    )
  end
  return nodes
end

--          ╭─────────────────────────────────────────────────────────╮
--          │                     python snippets                     │
--          ╰─────────────────────────────────────────────────────────╯

return {
  --  ──────────────────── python function definition ────────────────────
  s(
    { trig = "def", snippetType = "snippet" },
    fmt(
      [[
                def {func}({args}){ret}:
                    {doc}{body}
            ]],
      {
        func = i(1),
        args = i(2),
        ret = c(3, { t(""), sn(nil, { t(" -> "), i(1) }) }),
        doc = isn(4, {
          ut.ct(1, {
            t(""),
            -- NOTE we need to surround the `fmt` with `sn` to make this work
            sn(
              1,
              fmt(
                [[
                                    """{desc}"""

                                ]],
                { desc = i(1) }
              )
            ),
            sn(
              2,
              fmt(
                [[
                                    """{desc}

                                    Args:
                                    {args}

                                    Returns:
                                    {returns}
                                    """

                                ]],
                {
                  desc = i(1),
                  args = i(2), -- TODO should read from the args in the function
                  returns = i(3),
                }
              )
            ),
          }, {
            texts = {
              "(no docstring)",
              "(single line docstring)",
              "(full docstring)",
            },
          }),
        }, "$PARENT_INDENT\t"),
        body = i(0),
      }
    )
  ),
  --  ──────────────────────── python class init ─────────────────────────
  s(
    { trig = "init", snippetType = "snippet" },
    fmt([[def __init__(self{}):{}]], {
      d(1, py_init),
      d(2, to_init_assign, { 1 }),
    })
  ),
  --  ────────────────────────── python logging ──────────────────────────

  s(
    { trig = "logger", snippetType = "snippet" },
    fmt(
      [[
                {} = Logger(logger="{}", log_level={})
                {}.config(
                    log_name="{}",
                    log_dir="{}",
                    file_log={},
                    error_log={},
                    console_log={},
                    time_suffix={},
                )
                {}.link({})
      ]],
      {
        i(1, "name"),
        i(2, "logger_name"),
        c(3, get_log_LEVELS()),
        rep(1),
        i(4, "log_file_name"),
        i(5, "log_dir_name"),
        boolean_choice(6),
        boolean_choice(7),
        boolean_choice(8),
        boolean_choice(9),
        rep(1),
        d(
          10,
          ut.endless_items(true, arg_comma, arg_insert),
          {},
          { user_args = { ut.add_item, ut.remove_item } }
        ),
      }
    )
  ),
  -- ───────────────────────── python import ──────────────────────────
  s({
    trig = ";im",
    snippetType = "autosnippet",
    desc = "Python import",
  }, { t("import "), i(1) }),
  s(
    {
      trig = ";fim",
      snippetType = "autosnippet",
      desc = "Python from import",
    },
    fmt([[from {} import {}]], {
      i(1, "module"),
      d(
        2,
        ut.endless_items(true, arg_comma, arg_insert, { no_quote = true }),
        {},
        { user_args = { ut.add_item, ut.remove_item } }
      ),
    })
  ),
  --  ──────────────────────── python match case ─────────────────────────
  s({
    trig = "mc(%d+)",
    snippetType = "autosnippet",
    trigEngine = "pattern",
    desc = "Python match/case with N cases",
  }, d(1, match_case, {})),
  -- ─────────────────────────── python main ────────────────────────────
  s(
    { trig = ";main", snippetType = "autosnippet" },
    fmt('if __name__ == "__main__":\n\t{}', { i(1) })
  ),
  -- ───────────────────────── simple docstring ─────────────────────────
  s({ trig = ";sd", snippetType = "autosnippet" }, fmt('"""{}"""', { i(1) })),
  -- ──────────────────────────── for logger ────────────────────────────
  s(
    { trig = ";ilg", snippetType = "autosnippet" },
    fmt("import logging\nlogger = logging.getLogger(__name__)", {})
  ),
  s(
    { trig = ";lg", snippetType = "autosnippet" },
    fmta([[ logger.<>(<>)]], { c(1, get_log_levels()), ut.rc(2, py_string()) }),
    { ["user_text"] = i(1, "message") }
  ),
  -- ─────────────────────── for raise exceptions ───────────────────────
  s(
    { trig = ";re", snippetType = "autosnippet" },
    fmta([[raise <>(<>)]], { c(1, get_err_types()), ut.rc(2, py_string()) }),
    { ["user_text"] = i(1, "message") }
  ),
}
