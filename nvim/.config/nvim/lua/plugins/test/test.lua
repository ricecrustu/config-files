local bm_file = vim.fn.stdpath("config") .. "/session/bookmarks.lua"
local ok, bm = pcall(dofile, bm_file)
if not ok then
  vim.notify(bm, vim.log.levels.ERROR)
  bm = {}
end
local sn = "trauma"
if bm[sn] then
  for id, item in pairs(bm[sn]) do
    local path = item.path or item[1]
    local desc = item.desc or item[2] or id

    if not vim.startswith(path, "/") then
      path = vim.fn.getcwd() .. "/" .. path
    end
    print("Set mark at " .. path .. "with id " .. id)
  end
end
