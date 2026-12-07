-- ──────────────── print out current window information ────────────────
vim.api.nvim_create_user_command("WinInfo", function()
  local winid = vim.api.nvim_get_current_win()
  local bufnr = vim.api.nvim_win_get_buf(winid)
  local config = vim.api.nvim_win_get_config(winid)

  local info = {
    winid = winid,
    bufnr = bufnr,
    floating = config.relative ~= "",
    relative = config.relative,
    external = config.external or false,
    buftype = vim.bo[bufnr].buftype == "" and "normal" or vim.bo[bufnr].buftype,
    filetype = vim.bo[bufnr].filetype == "" and "none"
      or vim.bo[bufnr].filetype,
    bufname = vim.api.nvim_buf_get_name(bufnr),
    preview = vim.wo[winid].previewwindow,
    winhl = vim.wo[winid].winhl,
  }

  print(vim.inspect(info))
end, { desc = "Helper function to inspect current win status" })

vim.api.nvim_create_user_command("FormatDisable", function(args)
  if args.bang then
    -- FormatDisable! will disable formatting just for this buffer
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, {
  desc = "Disable autoformat-on-save",
  bang = true,
})

vim.api.nvim_create_user_command("FormatEnable", function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, {
  desc = "Re-enable autoformat-on-save",
})

vim.api.nvim_create_user_command("TestCmd", function()
  local stats = {
    tabstop = vim.bo.tabstop,
    shiftwidth_option = vim.bo.shiftwidth,
    effective_shiftwidth = vim.fn.shiftwidth(),
    softtabstop = vim.bo.softtabstop,
    expandtab = vim.bo.expandtab,
  }
  print(vim.inspect(stats))
end, { desc = "For testing" })
