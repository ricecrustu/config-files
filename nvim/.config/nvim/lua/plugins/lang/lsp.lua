return {
  "neovim/nvim-lspconfig",
  cond = not vim.g.vscode,
  event = { "BufReadPre", "BufNewFile", "BufWritePre" },
  dependencies = {
    "mason-org/mason.nvim",
    { "mason-org/mason-lspconfig.nvim", config = function() end },
  },
  config = function()
    local lhp = require("utils.lsp")
    -- ─────────────────────── Diagnostic Config ────────────────────────
    local diagnostic_signs = {
      [vim.diagnostic.severity.ERROR] = "󰅚",
      [vim.diagnostic.severity.WARN] = "󰀪",
      [vim.diagnostic.severity.INFO] = "󰋽",
      [vim.diagnostic.severity.HINT] = "",
    }

    -- See :help vim.diagnostic.Opts
    vim.diagnostic.config({
      virtual_lines = false,
      severity_sort = true,
      float = { border = "rounded", source = "if_many" },
      underline = { severity = vim.diagnostic.severity.ERROR },
      signs = {
        severity = {},
        text = diagnostic_signs,
        numhl = {
          [vim.diagnostic.severity.ERROR] = "ErrorMsg",
          [vim.diagnostic.severity.WARN] = "WarningMsg",
        },
      },
      virtual_text = {
        severity = {
          vim.diagnostic.severity.ERROR,
          vim.diagnostic.severity.WARN,
          vim.diagnostic.severity.INFO,
        },
        source = false,
        prefix = "",
        suffix = " ",
        spacing = 2,
        format = function(diagnostic)
          -- Only the first line of the message (many LSPs send multi-line ones).
          local first_line = diagnostic.message:match("^[^\n]*")
          return diagnostic_signs[diagnostic.severity] .. " " .. first_line
        end,
      },
    })

    -- ──────────────────── LSP Capabilities Config ─────────────────────
    local capabilities = require("blink.cmp").get_lsp_capabilities()
    local file_ops =
      { workspace = { willRenameFiles = true, didRenameFile = true } }
    if capabilities then
      vim.lsp.config(
        "*",
        { capabilities = vim.tbl_deep_extend("force", capabilities, file_ops) }
      )
    end

    -- ─────────────────────── LSP servers config ───────────────────────
    local servers = {
      -- ── LUA LSP config ──────────────────────────────────────────────
      lua_ls = {
        on_init = function(client)
          -- If the workspace has a .luarc.json (e.g. hyprland config), let it
          -- control the settings; only inject nvim-specific settings otherwise.
          if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if
              vim.uv.fs_stat(path .. "/.luarc.json")
              or vim.uv.fs_stat(path .. "/.luarc.jsonc")
            then
              return
            end
          end
          client.config.settings.Lua =
            vim.tbl_deep_extend("force", client.config.settings.Lua, {
              runtime = { version = "LuaJIT" },
              workspace = {
                checkThirdParty = false,
                library = { vim.env.VIMRUNTIME },
              },
              diagnostics = { globals = { "vim", "Snacks" } },
            })
        end,
        settings = {
          Lua = {
            codeLens = { enable = true },
            completion = { callSnippet = "Replace" },
            doc = { privateName = { "^_" } },
            hint = {
              enable = true,
              setType = false,
              paramType = true,
              paramName = "Disable",
              semicolon = "Disable",
              arrayIndex = "Disable",
            },
          },
        },
      },
      -- ── Python LSP config ───────────────────────────────────────────
      basedpyright = {
        root_markers = {
          "pyrightconfig.json",
          "uv.lock",
          "pyproject.toml",
          ".git",
        },
        settings = {
          basedpyright = {
            disableOrganizeImports = true, -- Using Ruff's import organizer
            analysis = {
              diagnosticMode = "openFilesOnly",
              typeCheckingMode = "recommended",
              autoSearchPaths = true,
              diagnosticSeverityOverrides = {
                reportAny = "none",
                reportExplicitAny = "none",
                reportUnusedImport = "none",
                reportUnusedVariable = "none",
              },
              inlayHints = {
                callArgumentNames = true,
                functionReturnTypes = true,
                variableTypes = false,
                genericTypes = false,
              },
            },
          },
        },
      },
      ruff = {
        init_options = {
          settings = { lint = { enable = true } },
        },
        handlers = lhp.ruff_handlers(),
      },
      -- ── Other LSP configs ───────────────────────────────────────────
      ltex_plus = {
        cmd_env = {
          JAVA_OPTS = "-Xms64m -Xmx1536m",
        },
        settings = {
          ltex = {
            checkFrequency = "save",
            sentenceCacheSize = 0,
            paragraphCacheTtlMinutes = 5,
            diagnosticSeverity = "hint",
          },
        },
      },
      bashls = {
        filetypes = { "sh", "bash", "zsh" },
        settings = {
          bashIde = {
            globPattern = "*@(.sh|.inc|.bash|.command|.zsh|.zshrc|.zprofile|.zshenv|.zlogin|.zlogout)",
          },
        },
      },
      tombi = {},
      jsonls = {},
      yamlls = {},
      copilot = {},
    }

    -- ────────────────────── ensure installation ───────────────────────
    local server_ls = vim.tbl_keys(servers)

    for server_name, server_setting in pairs(servers) do
      vim.lsp.config(server_name, server_setting)
    end

    require("mason-lspconfig").setup({
      ensure_installed = server_ls,
      automatic_enable = server_ls,
    })

    -- ──────────────────────── Custom LSP Commands ─────────────────────────
    vim.api.nvim_create_user_command("LspRestart", function()
      lhp.restart_lsp()
    end, { desc = "Restart LSP clients" })
    vim.api.nvim_create_user_command("LspRefresh", function()
      lhp.refresh_diagnostics()
    end, { desc = "Refresh LSP diagnostics" })
    vim.api.nvim_create_user_command(
      "LspStatus",
      lhp.lsp_status,
      { desc = "Show detailed LSP status" }
    )
    vim.api.nvim_create_user_command(
      "LspInfo",
      lhp.lsp_info,
      { desc = "Show comprehensive LSP information" }
    )
    vim.api.nvim_create_user_command(
      "LspCapabilities",
      lhp.check_lsp_capabilities,
      { desc = "Show LSP capabilities" }
    )
    vim.api.nvim_create_user_command(
      "LspDiagnostics",
      lhp.lsp_diagnostics_info,
      { desc = "Show LSP diagnostics count" }
    )
  end,
}
