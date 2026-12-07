local utils = require("focus.utils")
local autocmd = require("focus.autocmd")
local commands = require("focus.commands")
local functions = require("focus.functions")
local resizer = require("focus.resizer")
local Focus = {}

function Focus.setup(config)
  Focus.config = utils.setup_config(config)
  Focus.mode = "autoresize" -- persists across WinEnter until explicitly changed

  if Focus.config.enable then
    autocmd.setup(Focus.config)

    if Focus.config.commands then
      commands.setup()
    end

    if Focus.config.autoresize.enable then
      Focus.resize()
    end
  end
end

function Focus.resize(mode)
  -- Any explicit mode call persists it; WinEnter calls with no arg replay the last mode.
  if mode then
    Focus.mode = mode
  end
  local config =
    vim.tbl_deep_extend("force", Focus.config, vim.b.focus_config or {})
  resizer.resize(config, Focus.mode)
end

function Focus.focus_enable()
  functions.focus_enable()
end

function Focus.focus_disable()
  functions.focus_disable()
end

function Focus.focus_toggle()
  functions.focus_toggle()
end

function Focus.focus_maximise()
  functions.focus_maximise()
end

function Focus.focus_equalise()
  functions.focus_equalise()
end

function Focus.focus_autoresize()
  functions.focus_autoresize()
end

function Focus.focus_max_or_equal()
  functions.focus_max_or_equal()
end

function Focus.focus_disable_window()
  vim.w.focus_disable = true
  Focus.resize()
end

function Focus.focus_enable_window()
  vim.w.focus_disable = false
  Focus.resize()
end

function Focus.focus_toggle_window()
  vim.w.focus_disable = not (vim.w.focus_disable == true)
  Focus.resize()
end

function Focus.focus_disable_buffer()
  vim.b.focus_disable = true
  Focus.resize()
end

function Focus.focus_enable_buffer()
  vim.b.focus_disable = false
  Focus.resize()
end

function Focus.focus_toggle_buffer()
  vim.b.focus_disable = not (vim.b.focus_disable == true)
  Focus.resize()
end

return Focus
