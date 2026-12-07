local M = {}

function M.setup(config)
  local augroup = vim.api.nvim_create_augroup("Focus", { clear = true })

  -- Note: is_disabled() is NOT checked here — it's stale at setup time.
  -- resizer.resize() re-checks on every WinEnter trigger instead.
  if config.autoresize.enable then
    vim.api.nvim_create_autocmd("WinEnter", {
      group = augroup,
      callback = function(_)
        require("focus").resize()
      end,
      desc = "Resize splits",
    })
  end
end

return M
