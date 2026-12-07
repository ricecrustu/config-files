local ut = require("utils.luasnip")

return {
  s({
    trig = "tbf",
    snippetType = "autosnippet",
    desc = "the textbf command, either in insert mode or wrapping a visual selection",
  }, fmta("\\textbf{<>}", { d(1, ut.visualSelectionOrInsert) })),
  s({
    trig = "tit",
    snippetType = "autosnippet",
    desc = "the textit command, either in insert mode or wrapping a visual selection",
  }, fmta("\\textit{<>}", { d(1, ut.visualSelectionOrInsert) })),
  s({
    trig = "tsc",
    snippetType = "autosnippet",
    desc = "the textsc command, either in insert mode or wrapping a visual selection",
  }, fmta("\\textsc{<>}", { d(1, ut.visualSelectionOrInsert) })),
  s({
    trig = "ttt",
    snippetType = "autosnippet",
    desc = "the texttt command, either in insert mode or wrapping a visual selection",
  }, fmta("\\texttt{<>}", { d(1, ut.visualSelectionOrInsert) })),
  s({
    trig = "emph",
    snippetType = "autosnippet",
    desc = "the emph command, either in insert mode or wrapping a visual selection",
  }, fmta("\\emph{<>}", { d(1, ut.visualSelectionOrInsert) })),
  s(
    {
      trig = "href",
      snippetType = "snippet",
      desc = "href with placeholders to remind you of the order",
    },
    fmta([[\href{<>}{<>}]], { i(1, "url"), i(2, "display name") })
  ),
  --autotrigger latex quotation marks
  s(
    {
      trig = "quote",
      snippetType = "snippet",
      desc = "quotation marks (enquote)",
    },
    fmta([[\enquote{<>}]], { i(1, "text") })
  ),
}
