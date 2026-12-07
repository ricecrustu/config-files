local M = {}
local ut = require("utils.helpers")

--          ╭─────────────────────────────────────────────────────────╮
--          │                     Snacks terminal                     │
--          ╰─────────────────────────────────────────────────────────╯

-- Terminal Mappings
function M.term_nav(dir)
  return function(self)
    return self:is_floating() and "<c-" .. dir .. ">"
      or vim.schedule(function()
        vim.cmd.wincmd(dir)
      end)
  end
end

-- module-level ref to the current uv run terminal (shared by the maps below)
local run_term

local function snacks_term_run(cmd)
  return require("snacks.terminal").open(cmd, {
    cwd = vim.fn.getcwd(),
    start_insert = false,
    auto_insert = false,
    auto_close = false,
    win = { width = 0.6, height = 0.6, border = "rounded" },
  })
end

local function is_snacks_scratch(buf)
  buf = buf or 0
  local root = Snacks.config.get("scratch", {}).root
  local rsub = root:sub(#vim.fn.expand("$HOME") + 1, #root)
  local name = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
  return string.match(name, rsub .. "$")
end

function M.run_python_uv()
  -- replace a previous run so background jobs don't stack up
  if run_term and run_term:buf_valid() then
    run_term:close()
  end

  local mode = vim.fn.mode(true)
  local is_visual = ut.is_visual_mode(mode)

  if is_visual or is_snacks_scratch() then
    local code
    if is_visual then
      code = ut.get_visual_selection(mode)
    else
      code = ut.get_buf_lines()
    end

    if code:match("^%s*$") then
      return vim.notify("No Python code selected", vim.log.levels.WARN)
    end

    run_term = snacks_term_run({ "uv", "run", "python", "-c", code })
  else
    local file = vim.fn.expand("%:p")
    if file == "" then
      return vim.notify(
        "Buffer has no file to run; save it first",
        vim.log.levels.WARN
      )
    end
    vim.cmd("silent write")
    run_term = snacks_term_run({ "uv", "run", file })
  end
end

function M.toggle_run_term()
  if run_term and run_term:buf_valid() then
    run_term:toggle()
  else
    vim.notify("No run terminal", vim.log.levels.INFO)
  end
end

function M.close_run_term()
  if run_term and run_term:buf_valid() then
    run_term:close() -- buf == scratch_buf, so this wipes the buffer and kills the job
    run_term = nil
  else
    vim.notify("No run terminal", vim.log.levels.INFO)
  end
end

return M
