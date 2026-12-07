-- a helper function to generate arbitrarily sized matrices.
--https://github.com/evesdropper/luasnip-latex-snippets.nvim/blob/main/lua/luasnip-latex-snippets/luasnippets/tex/math.lua
--
local function generate_cells(rows, cols)
  local nodes = {}
  local ins_indx = 1
  for j = 1, rows do
    table.insert(nodes, r(ins_indx, tostring(j) .. "x1", i(1)))
    ins_indx = ins_indx + 1
    for k = 2, cols do
      table.insert(nodes, t(" & "))
      table.insert(nodes, r(ins_indx, tostring(j) .. "x" .. tostring(k), i(1)))
      ins_indx = ins_indx + 1
    end
    table.insert(nodes, t({ "\\\\", "" }))
  end
  -- fix last node.
  nodes[#nodes] = t("\\\\")
  return sn(nil, nodes)
end
--
local function generate_matrix(_, snip)
  local rows = tonumber(snip.captures[2])
  local cols = tonumber(snip.captures[3])
  return generate_cells(rows, cols)
end

local function generate_table(_, snip)
  local rows = tonumber(snip.snippet.captures[1]) or 1
  local cols = tonumber(snip.snippet.captures[2]) or 1
  return generate_cells(rows, cols)
end

local fig_feta = fmta(
  [[
    \centering
    \includegraphics[width=\columnwith]{<>}
    \caption{
        \textbf{<>}
        <>
        }
    \label{fig:<>}

  ]],
  {
    i(1, "filename"),
    i(2, "captionBold"),
    i(3, "captionText"),
    i(4, "figureLabel"),
  }
)

local tbl_inner_fmta = fmta(
  [[
    \begin{tblr}{
        colspec = {<>},
        # hline{1, Z} = {1pt, solid},
        # hline{2} = {0.7pt, solid}
      }
      <>
    \end{tblr}
  ]],
  {
    f(function(_, parent)
      local cols = tonumber(parent.snippet.captures[2])
      return string.rep("X", cols or 1)
    end, {}),
    d(1, generate_table),
  }
)

--          ╭─────────────────────────────────────────────────────────╮
--          │                      env snipptes                       │
--          ╰─────────────────────────────────────────────────────────╯

return {
  s(
    {
      trig = "eq",
      snippetType = "snippet",
      desc = "A LaTeX equation environment",
    },
    fmta(
      [[
        \begin{equation}
            <>
        \end{equation}

      ]],
      { i(1) }
    )
  ),

  s({ trig = "fig", snippetType = "snippet", desc = "A figure environment" }, {
    c(1, {
      sn(nil, { t("\\begin{figure}"), r(1, "fig_feta"), t("\\end{figure}") }),
      sn(nil, { t("\\begin{figure*}"), r(1, "fig_feta"), t("\\end{figure*}") }),
    }),
  }, { stored = { ["fig_feta"] = fig_feta } }),

  s(
    {
      trig = "env",
      snippetType = "snippet",
      desc = "Begin and end an arbitrary environment",
    },
    fmta(
      [[
        \begin{<>}
            <>
        \end{<>}

      ]],
      { i(1), i(2), rep(1) }
    )
  ),

  s(
    {
      trig = "cases",
      snippetType = "snippet",
      desc = "Set up a case statement (requires amsmath)",
    },
    fmta(
      [[
        \begin{cases}
            <> & \text{<> $<>$} \\
            <> & \text{<> $<>$}
        \end{cases}
      ]],
      { i(1, "0"), i(2, "if"), i(3, "x<0"), i(4, "1"), i(5, "if"), i(6, "x>0") }
    )
  ),

  s(
    {
      trig = "mat",
      snippetType = "snippet",
      desc = "Set up a 2x2 matrix (requires amsmath)",
      show_condition = require("utils.luasnip").is_math,
    },
    fmta(
      [[
        \begin{pmatrix}
            <> & <> \\
            <> & <> 
        \end{pmatrix}
      ]],
      { i(1), i(2), i(3), i(4) }
    )
  ),
  -- arbitrarily sized matrices
  s(
    {
      trig = "([%sbBpvV])Mat(%d+)x(%d+)",
      snippetType = "autosnippet",
      regTrig = true,
      wordTrig = false,
      desc = "[bBpvV]matrix of A x B size",
      show_condition = require("utils.luasnip").is_math,
    },
    fmta(
      [[
        \begin{<>}
        <>
        \end{<>}
      ]],
      {
        f(function(_, snip)
          if snip.captures[1] == " " then
            return "matrix"
          else
            return snip.captures[1] .. "matrix"
          end
        end),
        d(1, generate_matrix),
        f(function(_, snip)
          if snip.captures[1] == " " then
            return "matrix"
          else
            return snip.captures[1] .. "matrix"
          end
        end),
      }
    )
  ),
  s(
    {
      trig = "tbl(%d+)x(%d+)",
      snippetType = "autosnippet",
      regTrig = true,
      wordTrig = false,
      desc = "tblr table of A x B size",
    },
    fmta(
      [[
        \begin{<>}
            <>
            \caption{
                \textbf{<>}
                <>
                }
            \label{tab:<>}
        \end{<>}

      ]],
      {
        c(1, { t("table"), t("table*") }),
        c(2, {
          sn(
            nil,
            {
              t("\\centering \\small \\resizebox{\\textwidth}{!}{"),
              r(1, "tbl"),
              t("}"),
            }
          ),
          sn(nil, { t("\\centering"), r(1, "tbl") }),
        }),
        i(3, "captionBold"),
        i(4, "captionText"),
        i(5, "tableLabel"),
        rep(1),
      }
    ),
    { stored = { ["tbl"] = tbl_inner_fmta } }
  ),
}
