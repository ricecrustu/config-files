return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    version = false,
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile", "BufWritePre" },
    cmd = { "TSUpdateSync", "TSUpdate", "TSLog", "TSInstall" },
    opts_extend = { "ensure_installed" },
    opts = {
      highlight = { enable = true, disable = { "latex" } },
      indent = { enable = true },
      folds = { enable = true },
      ensure_installed = {
        "bash",
        "diff",
        "html",
        "javascript",
        "jsdoc",
        "json",
        "lua",
        "luadoc",
        "luap",
        "markdown",
        "markdown_inline",
        "printf",
        "python",
        "query",
        "regex",
        "vim",
        "vimdoc",
        "xml",
        "toml",
        "yaml",
        "gitignore",
        "bibtex",
        "latex",
      },
    },
    ---@param opts TSConfig
    config = function(_, opts)
      local TS = require("nvim-treesitter")
      local Tut = require("utils.treesitter")

      if not TS.get_installed then
        vim.notify(
          "Please use `:Lazy` and update `nvim-treesitter`",
          vim.log.levels.ERROR
        )
      elseif type(opts.ensure_installed) ~= "table" then
        vim.notify(
          "`nvim-treesitter` opts.ensure_installed must be a table",
          vim.log.levels.ERROR
        )
      end

      TS.setup(opts)
      Tut.get_installed(true)

      -- register the parser for specific parsers
      vim.treesitter.language.register("json", "jsonl")

      -- install missing parsers
      local install = vim.tbl_filter(function(lang)
        return not Tut.have(lang)
      end, opts.ensure_installed or {})
      if #install > 0 then
        Tut.ensure_treesitter_cli(function()
          TS.install(install, { summary = true }):await(function()
            Tut.get_installed(true) -- refresh the installed langs
          end)
        end)
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
        callback = function(ev)
          local ft, lang = ev.match, vim.treesitter.language.get_lang(ev.match)
          if not Tut.have(ft) then
            return
          end

          ---@param feat string
          ---@param query string
          local function enabled(feat, query)
            local f = opts[feat] or {}
            return f.enable ~= false
              and not (type(f.disable) == "table" and vim.tbl_contains(
                f.disable,
                lang
              ))
              and Tut.have(ft, query)
          end

          -- highlighting
          if enabled("highlight", "highlights") then
            pcall(vim.treesitter.start, ev.buf)
          end

          -- indents
          if enabled("indent", "indents") then
            vim.bo.indentexpr = "v:lua.require'utils.treesitter'.indentexpr()"
          end

          -- folds
          if enabled("folds", "folds") then
            vim.wo.foldexpr = "v:lua.require'utils.treesitter'.foldexpr()"
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    event = "VeryLazy",
    opts = {
      move = {
        enable = true,
        set_jumps = true, -- whether to set jumps in the jumplist
        -- LazyVim extention to create buffer-local keymaps
        keys = {
          goto_next_start = {
            ["]f"] = "@function.outer",
            ["]c"] = "@class.outer",
            ["]a"] = "@parameter.inner",
          },
          goto_next_end = {
            ["]F"] = "@function.outer",
            ["]C"] = "@class.outer",
            ["]A"] = "@parameter.inner",
          },
          goto_previous_start = {
            ["[f"] = "@function.outer",
            ["[c"] = "@class.outer",
            ["[a"] = "@parameter.inner",
          },
          goto_previous_end = {
            ["[F"] = "@function.outer",
            ["[C"] = "@class.outer",
            ["[A"] = "@parameter.inner",
          },
        },
      },
    },
    config = function(_, opts)
      local TS = require("nvim-treesitter-textobjects")
      local Tut = require("utils.treesitter")
      TS.setup(opts)

      local function attach(buf)
        local ft = vim.bo[buf].filetype
        if
          not (
            vim.tbl_get(opts, "move", "enable") and Tut.have(ft, "textobjects")
          )
        then
          return
        end
        ---@type table<string, table<string, string>>
        local moves = vim.tbl_get(opts, "move", "keys") or {}

        for method, keymaps in pairs(moves) do
          for key, query in pairs(keymaps) do
            local queries = type(query) == "table" and query or { query }
            local parts = {}
            for _, q in ipairs(queries) do
              local part = q:gsub("@", ""):gsub("%..*", "")
              part = part:sub(1, 1):upper() .. part:sub(2)
              table.insert(parts, part)
            end
            local desc = table.concat(parts, " or ")
            desc = (key:sub(1, 1) == "[" and "Prev " or "Next ") .. desc
            desc = desc
              .. (key:sub(2, 2) == key:sub(2, 2):upper() and " End" or " Start")
            vim.keymap.set({ "n", "x", "o" }, key, function()
              if vim.wo.diff and key:find("[cC]") then
                return vim.cmd("normal! " .. key)
              end
              require("nvim-treesitter-textobjects.move")[method](
                query,
                "textobjects"
              )
            end, {
              buffer = buf,
              desc = desc,
              silent = true,
            })
          end
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup(
          "treesitter_textobjects",
          { clear = true }
        ),
        callback = function(ev)
          attach(ev.buf)
        end,
      })
      vim.tbl_map(attach, vim.api.nvim_list_bufs())
    end,
  },
}
