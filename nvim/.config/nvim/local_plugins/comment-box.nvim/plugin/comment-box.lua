--            ╭─────────────────────────────────────────────────────────╮
--            │                        COMMANDS                         │
--            ╰─────────────────────────────────────────────────────────╯

local function register_range_command(name, method, desc)
  vim.api.nvim_create_user_command(name, function(opts)
    require("comment-box")[method](opts.args, opts.line1, opts.line2)
  end, {
    nargs = "?",
    range = 2,
    desc = desc,
  })
end

local function register_line_command(name, method, desc)
  vim.api.nvim_create_user_command(name, function(opts)
    require("comment-box")[method](opts.args)
  end, {
    nargs = "?",
    desc = desc,
  })
end

local box_commands = {
  { "CBllbox", "llbox", "Print a left aligned box with text left aligned" },
  { "CBlcbox", "lcbox", "Print a left aligned box with text centered" },
  { "CBlrbox", "lrbox", "Print a left aligned box with text right aligned" },
  { "CBclbox", "clbox", "Print a centered box with text left aligned" },
  { "CBccbox", "ccbox", "Print a centered box with text centered" },
  { "CBcrbox", "crbox", "Print a centered box with text right aligned" },
  { "CBrlbox", "rlbox", "Print a right aligned box with text left aligned" },
  { "CBrcbox", "rcbox", "Print a right aligned box with text centered" },
  { "CBrrbox", "rrbox", "Print a right aligned box with text right aligned" },
  { "CBlabox", "labox", "Print a left aligned adapted box" },
  { "CBcabox", "cabox", "Print a centered adapted box" },
  { "CBrabox", "rabox", "Print a right aligned adapted box" },

  -- Deprecated compatibility aliases.
  { "CBalbox", "albox", "Print a left aligned adapted box" },
  { "CBacbox", "acbox", "Print a centered adapted box" },
  { "CBarbox", "arbox", "Print a right aligned adapted box" },
}

for _, command in ipairs(box_commands) do
  register_range_command(command[1], command[2], command[3])
end

vim.api.nvim_create_user_command("CBd", function(opts)
  require("comment-box").dbox(opts.line1, opts.line2)
end, {
  nargs = "?",
  range = 2,
  desc = "Remove a box or a titled line",
})

vim.api.nvim_create_user_command("CBy", function(opts)
  require("comment-box").yank(opts.line1, opts.line2)
end, {
  nargs = "?",
  range = 2,
  desc = "Yank the content of a box or a titled line",
})

local line_commands = {
  { "CBline", "line", "Print a left aligned line" },
  { "CBlline", "line", "Print a left aligned line" },
  { "CBcline", "cline", "Print a centered line" },
  { "CBrline", "rline", "Print a right aligned line" },
}

for _, command in ipairs(line_commands) do
  register_line_command(command[1], command[2], command[3])
end

local titled_line_commands = {
  {
    "CBllline",
    "llline",
    "Print a left aligned titled line with title left aligned",
  },
  {
    "CBlcline",
    "lcline",
    "Print a left aligned titled line with title centered",
  },
  {
    "CBlrline",
    "lrline",
    "Print a left aligned titled line with title right aligned",
  },
  {
    "CBclline",
    "clline",
    "Print a centered titled line with title left aligned",
  },
  { "CBccline", "ccline", "Print a centered titled line with title centered" },
  {
    "CBcrline",
    "crline",
    "Print a centered titled line with title right aligned",
  },
  {
    "CBrlline",
    "rlline",
    "Print a right aligned titled line with title left aligned",
  },
  {
    "CBrcline",
    "rcline",
    "Print a right aligned titled line with title centered",
  },
  {
    "CBrrline",
    "rrline",
    "Print a right aligned titled line with title right aligned",
  },
}

for _, command in ipairs(titled_line_commands) do
  register_range_command(command[1], command[2], command[3])
end

vim.api.nvim_create_user_command("CBcatalog", function()
  require("comment-box").catalog()
end, { desc = "Open the catalog" })
