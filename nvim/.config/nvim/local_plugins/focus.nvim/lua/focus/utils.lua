local M = {}

-- Compute once at module load; vim.fn.has drops into Vimscript on every call
local is_nvim_011 = vim.fn.has("nvim-0.11") == 1
local validate_max = is_nvim_011 and 3 or 4

local default_config = {
  enable = true,
  commands = true,
  autoresize = {
    enable = true,
    width_ratio = 0.618,
    height_ratio = 0.618,
    minwidth = 1,
    minheight = 1,
    focusedwindow_minwidth = 0, -- Force minimum width for the focused window
    focusedwindow_minheight = 0,
    ignored_buftype = {}, -- Buftypes whose windows are never resized
    ignored_filetype = {}, -- Filetypes whose windows are never resized
    -- fixed: list of { name, width?, height? } — name matches buftype, filetype,
    -- or the trailing portion of the buffer's full path. At least one of width/height
    -- must be a number; the other is optional.
    fixed = {},
  },
}

local function validate(T)
  if is_nvim_011 then
    -- nvim 0.11+ API: vim.validate(name, value, type, optional?)
    -- Build a fresh local table per spec to avoid mutating the caller's tables
    for name, spec in pairs(T) do
      local s = { name }
      for i = 1, math.min(#spec, validate_max) do
        s[i + 1] = spec[i]
      end
      vim.validate(unpack(s))
    end
  else
    -- Legacy API: vim.validate({ name = {value, type, optional} })
    local copy = {}
    for name, spec in pairs(T) do
      local s = {}
      for i = 1, math.min(#spec, validate_max) do
        s[i] = spec[i]
      end
      copy[name] = s
    end
    vim.validate(copy)
  end
end

function M.is_disabled()
  return vim.g.focus_disable == true
    or vim.w.focus_disable == true
    or vim.b.focus_disable == true
end

function M.setup_config(config)
  validate({ config = { config, "table", true } })

  config = vim.tbl_deep_extend("force", default_config, config or {})

  validate({
    enable = { config.enable, "boolean" },
    commands = { config.commands, "boolean" },
    autoresize = { config.autoresize, "table", true },
  })

  validate({
    ["autoresize.enable"] = { config.autoresize.enable, "boolean" },
    ["autoresize.width_ratio"] = { config.autoresize.width_ratio, "number" },
    ["autoresize.height_ratio"] = { config.autoresize.height_ratio, "number" },
    ["autoresize.minwidth"] = { config.autoresize.minwidth, "number" },
    ["autoresize.minheight"] = { config.autoresize.minheight, "number" },
    ["autoresize.focusedwindow_minwidth"] = {
      config.autoresize.focusedwindow_minwidth,
      "number",
    },
    ["autoresize.focusedwindow_minheight"] = {
      config.autoresize.focusedwindow_minheight,
      "number",
    },
    ["autoresize.ignored_buftype"] = {
      config.autoresize.ignored_buftype,
      "table",
    },
    ["autoresize.ignored_filetype"] = {
      config.autoresize.ignored_filetype,
      "table",
    },
    ["autoresize.fixed"] = { config.autoresize.fixed, "table" },
  })

  -- Validate each fixed entry: name required, at least one of width/height required
  for i, entry in ipairs(config.autoresize.fixed) do
    if type(entry.name) ~= "string" then
      error(("autoresize.fixed[%d].name must be a string"):format(i), 2)
    end
    if type(entry.width) ~= "number" and type(entry.height) ~= "number" then
      error(
        ("autoresize.fixed[%d] must have at least one of width or height as a number"):format(
          i
        ),
        2
      )
    end
  end

  return config
end

return M
