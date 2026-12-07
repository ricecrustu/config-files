local M = {}

--- Ancestry of a symbol item, root-first, as { name, kind } segments.
--- Trouble drops the LSP `children` array when flattening, but each item keeps a
--- `parent` reference, so the chain is only reachable bottom-up.
---@param item table
---@return {name:string, kind:string}[]
local function symbol_chain(item)
  local chain = {}
  local node, depth = item, 0
  while node and depth < 100 do
    local inner = node.item or {}
    local name = node["symbol.name"] or (inner.symbol or {}).name
    if name == nil or name == "" then
      break
    end
    table.insert(
      chain,
      1,
      { name = tostring(name), kind = tostring(inner.kind or "") }
    )
    node = node.parent
    depth = depth + 1
  end
  return chain
end

--- JSONPath: array indices become [n], object keys stay dotted.
--- A segment is an index when its PARENT is an Array.
local function fmt_json(chain)
  local out = ""
  for i, seg in ipairs(chain) do
    local parent = chain[i - 1]
    if parent and parent.kind == "Array" then
      out = out .. "[" .. seg.name .. "]"
    else
      out = out .. (out ~= "" and "." or "") .. seg.name
    end
  end
  return out
end

--- Dotted module path of a python file, walking up while __init__.py exists so
--- the result is actually importable (pkg.sub.mod), not just the basename.
local function python_module(file)
  if not file or file == "" then
    return ""
  end
  local parts = { vim.fn.fnamemodify(file, ":t:r") }
  local dir = vim.fs.dirname(file)
  while
    dir
    and dir ~= "/"
    and dir ~= "."
    and vim.uv.fs_stat(dir .. "/__init__.py")
  do
    table.insert(parts, 1, vim.fs.basename(dir))
    dir = vim.fs.dirname(dir)
  end
  return table.concat(parts, ".")
end

--- Import-style: pkg.module.Class.method
local function fmt_python(chain, item)
  local names = vim.tbl_map(function(s)
    return s.name
  end, chain)
  local mod = python_module(item.filename)
  local sym = table.concat(names, ".")
  if mod == "" then
    return sym
  end
  return sym ~= "" and (mod .. "." .. sym) or mod
end

--- Wiki link: [[note#Heading]]
local function fmt_markdown(chain, item)
  local note = vim.fn.fnamemodify(item.filename or "", ":t:r")
  if #chain == 0 then
    return "[[" .. note .. "]]"
  else
    local last = chain[#chain]
    return "[[" .. note .. "#" .. last.name:gsub("^%s*#+%s+", "") .. "]]"
  end
end

--- Fallback: plain dotted path.
local function fmt_dotted(chain)
  return table.concat(
    vim.tbl_map(function(s)
      return s.name
    end, chain),
    "."
  )
end

local FORMATTERS = {
  json = fmt_json,
  jsonc = fmt_json,
  json5 = fmt_json,
  toml = fmt_json,
  yaml = fmt_json,
  python = fmt_python,
  markdown = fmt_markdown,
}

--- Copy the path of the item under the cursor, shaped per filetype.
---@param _view table
---@param ctx table
function M.copy_path(_view, ctx)
  local item = ctx and ctx.item
  if not item then
    vim.notify("Trouble: no item under cursor", vim.log.levels.WARN)
    return
  end
  local chain = symbol_chain(item)
  if #chain == 0 then
    vim.notify("Trouble: no symbol path for this item", vim.log.levels.WARN)
    return
  end
  local ft = (
    item.buf
    and vim.api.nvim_buf_is_valid(item.buf)
    and vim.bo[item.buf].filetype
  )
    or vim.filetype.match({ filename = item.filename or "" })
    or ""
  local path = (FORMATTERS[ft] or fmt_dotted)(chain, item)
  vim.fn.setreg(vim.v.register, path)
  vim.notify("Copied path: " .. path)
end

function M.regex_filter(view)
  local container_types = require("utils.helpers").CONTAINER_KINDS
  vim.ui.input({ prompt = "Trouble regex filter: " }, function(input)
    if not input or input == "" then
      view:filter({}, { id = "regex", del = true })
      return
    end
    local ok, re = pcall(vim.regex, input)
    if not ok then
      vim.notify("Invalid regex: " .. input, vim.log.levels.WARN)
      return
    end
    view:filter({
      function(item)
        local inner = item.item or {}
        local sym = inner.symbol or {}
        local name = item["symbol.name"] or sym.name
        local hay
        if type(name) == "string" and name ~= "" then
          hay = name
          -- Only leaves contribute a value. A container's source
          -- line spans its children, so matching it would make a
          -- parent match whatever any child contains.
          if not container_types[tostring(inner.kind)] then
            local value = inner.text
            if value ~= nil and value ~= "" then
              hay = hay .. " " .. tostring(value)
            end
          end
        else
          -- Diagnostics / qflist / etc.
          hay = table.concat({
            inner.message or "",
            inner.text or "",
            item.basename or "",
          }, " ")
        end
        return re:match_str(hay) ~= nil
      end,
    }, { id = "regex", template = "{hl:Title}Filter:{hl} /" .. input .. "/" })
  end)
end

return M
