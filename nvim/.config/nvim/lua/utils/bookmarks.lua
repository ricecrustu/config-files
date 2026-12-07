local BM = {}

-- ───────────────────────── Trauma bookmarks ──────────────────────────
BM.trauma = {
  a = { path = "src/trauma/agent", desc = "agent" },
  c = { path = "src/trauma/configs", desc = "configs" },
  d = { path = "src/trauma/data", desc = "data" },
  e = { path = "src/trauma/evaluation", desc = "evaluation" },
  r = { path = "src/trauma/results", desc = "results" },
  f = { path = "src/trauma/finetune", desc = "finetune" },
  l = { path = "src/trauma/logs", desc = "logs" },
  p = { path = "src/trauma/prompts", desc = "prompts" },
  s = { path = "src/trauma/langserve", desc = "langserve" },
  C = { path = "src/trauma/CAPS", desc = "CAPS" },
  D = { path = "docs", desc = "Documents" },
  L = { path = "src/trauma/llms/src/llms", desc = "llms" },
  U = { path = "src/trauma/utils/src/utils", desc = "utils" },
}

BM.dotfiles = {
  e = { path = "espanso/.config/espanso", desc = "espanso" },
  g = { path = "ghostty/.config/ghostty", desc = "ghostty" },
  h = { path = "hypr/.config/hypr", desc = "hyprland" },
  n = { path = "nvim/.config/nvim", desc = "neovim" },
  y = { path = "yazi/.config/yazi", desc = "yazi" },
  z = { path = "zsh", desc = "zsh" },
}

BM.obsidian_work = {
  a = { path = "Archived", desc = "Archived" },
  k = { path = "Korean", desc = "Korean" },
  n = { path = "NLP", desc = "NLP" },
  r = { path = "Research", desc = "Research" },
  t = { path = "Research/Truama", desc = "Trauma Project" },
  w = { path = "Work", desc = "Work" },
  T = { path = "templates", desc = "templates" },
}

BM.obsidian_work = {
  c = { path = "Configurations", desc = "Configurations" },
  d = { path = "Daily", desc = "Daily" },
  T = { path = "templates", desc = "templates" },
}

return BM
