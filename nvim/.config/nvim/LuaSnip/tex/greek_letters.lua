local ut = require("utils.luasnip")

return {
  --autotrigger greek letters, with choice nodes for pi/phi, epsilon/eta, tau/theta...
  s(
    {
      trig = ";a",
      snippetType = "autosnippet",
      desc = "alpha",
      wordTrig = false,
    },
    { t("\\alpha") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";b",
      snippetType = "autosnippet",
      desc = "beta",
      wordTrig = false,
    },
    { t("\\beta") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";B",
      snippetType = "autosnippet",
      desc = "Beta",
      wordTrig = false,
    },
    { t("\\Beta") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";g",
      snippetType = "autosnippet",
      desc = "gamma",
      wordTrig = false,
    },
    { t("\\gamma") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";G",
      snippetType = "autosnippet",
      desc = "Gamma",
      wordTrig = false,
    },
    { t("\\Gamma") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";d",
      snippetType = "autosnippet",
      desc = "delta",
      wordTrig = false,
    },
    { t("\\delta") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";D",
      snippetType = "autosnippet",
      desc = "Delta",
      wordTrig = false,
    },
    { t("\\Delta") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";z",
      snippetType = "autosnippet",
      desc = "zeta",
      wordTrig = false,
    },
    { t("\\zeta") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";k",
      snippetType = "autosnippet",
      desc = "kappa",
      wordTrig = false,
    },
    { t("\\kappa") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";l",
      snippetType = "autosnippet",
      desc = "lambda",
      wordTrig = false,
    },
    { t("\\lambda") },
    { condition = ut.is_math }
  ),
  s(
    { trig = ";m", snippetType = "autosnippet", desc = "mu", wordTrig = false },
    { t("\\mu") },
    { condition = ut.is_math }
  ),
  s(
    { trig = ";n", snippetType = "autosnippet", desc = "nu", wordTrig = false },
    { t("\\nu") },
    { condition = ut.is_math }
  ),
  s(
    { trig = ";x", snippetType = "autosnippet", desc = "xi", wordTrig = false },
    { t("\\xi") },
    { condition = ut.is_math }
  ),
  s(
    { trig = ";r", snippetType = "autosnippet", desc = "rho", wordTrig = false },
    { t("\\rho") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";s",
      snippetType = "autosnippet",
      desc = "sigma",
      wordTrig = false,
    },
    { t("\\sigma") },
    { condition = ut.is_math }
  ),
  s(
    { trig = ";c", snippetType = "autosnippet", desc = "chi", wordTrig = false },
    { t("\\chi") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";w",
      snippetType = "autosnippet",
      desc = "omega",
      wordTrig = false,
    },
    { t("\\omega") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";W",
      snippetType = "autosnippet",
      desc = "Omega",
      wordTrig = false,
    },
    { t("\\Omega") },
    { condition = ut.is_math }
  ),
  s(
    { trig = ";t", snippetType = "autosnippet", desc = "tau", wordTrig = false },
    { t("\\tau") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = "\\th",
      snippetType = "autosnippet",
      desc = "theta",
      wordTrig = false,
    },
    { t("\\theta") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = ";e",
      snippetType = "autosnippet",
      desc = "epsilon",
      wordTrig = false,
    },
    { t("\\epsilon") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = "\\epsilont",
      snippetType = "autosnippet",
      desc = "eta",
      wordTrig = false,
    },
    { t("\\eta") },
    { condition = ut.is_math }
  ),
  s(
    { trig = ";p", snippetType = "autosnippet", desc = "pi", wordTrig = false },
    { t("\\pi") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = "\\ph",
      snippetType = "autosnippet",
      desc = "phi",
      wordTrig = false,
    },
    { t("\\phi") },
    { condition = ut.is_math }
  ),
  s(
    {
      trig = "\\ps",
      snippetType = "autosnippet",
      desc = "psi",
      wordTrig = false,
    },
    { t("\\psi") },
    { condition = ut.is_math }
  ),
}
