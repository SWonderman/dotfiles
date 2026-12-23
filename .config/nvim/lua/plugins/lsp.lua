return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },
  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      { 'j-hui/fidget.nvim', opts = {} },

      -- Allows extra capabilities provided by blink.cmp
      'saghen/blink.cmp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('sw-lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
          map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
          map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
          map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
          map('grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
          map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          map('gO', require('telescope.builtin').lsp_document_symbols, 'Open Document Symbols')
          map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')
          map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition')

          -- JetBrains-style "Find Usages"
          map('<leader>u', function()
            require('telescope.builtin').lsp_references { include_declaration = false }
          end, 'Find [U]sages')

          -- Resync the language server(s) for this buffer.
          map('<leader>lr', function()
            local names = {}
            for _, c in ipairs(vim.lsp.get_clients { bufnr = event.buf }) do
              table.insert(names, c.name)
            end
            vim.cmd('LspRestart ' .. table.concat(names, ' '))
            vim.notify('LSP restarted: ' .. table.concat(names, ', '), vim.log.levels.INFO)
          end, '[L]SP [R]esync (re-scan for new files)')

          -- This function resolves a difference between neovim nightly (version 0.11) and stable (version 0.10)
          ---@param client vim.lsp.Client
          ---@param method vim.lsp.protocol.Method
          ---@param bufnr? integer some lsp support methods only in specific files
          ---@return boolean
          local function client_supports_method(client, method, bufnr)
            if vim.fn.has 'nvim-0.11' == 1 then
              return client:supports_method(method, bufnr)
            else
              return client.supports_method(method, { bufnr = bufnr })
            end
          end

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('sw-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('sw-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'sw-lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            -- Hidden by default; reveal derived types on demand.
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- Diagnostic Config
      -- See :help vim.diagnostic.Opts
      vim.diagnostic.config {
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {},
        virtual_text = {
          source = 'if_many',
          spacing = 2,
          format = function(diagnostic)
            local diagnostic_message = {
              [vim.diagnostic.severity.ERROR] = diagnostic.message,
              [vim.diagnostic.severity.WARN] = diagnostic.message,
              [vim.diagnostic.severity.INFO] = diagnostic.message,
              [vim.diagnostic.severity.HINT] = diagnostic.message,
            }
            return diagnostic_message[diagnostic.severity]
          end,
        },
      }

      local capabilities = require('blink.cmp').get_lsp_capabilities()

      local ok_fileops, fileops = pcall(require, 'lsp-file-operations')
      if ok_fileops then
        capabilities = vim.tbl_deep_extend('force', capabilities, fileops.default_capabilities())
      end

      local servers = {
        gopls = {},

        clangd = {},

        rust_analyzer = {},

        vtsls = {
          settings = {
            typescript = {
              inlayHints = {
                parameterNames = { enabled = 'literals' },
                variableTypes = { enabled = true },
                propertyDeclarationTypes = { enabled = true },
                functionLikeReturnTypes = { enabled = true },
              },
            },
            javascript = {
              inlayHints = {
                parameterNames = { enabled = 'literals' },
                variableTypes = { enabled = true },
                propertyDeclarationTypes = { enabled = true },
                functionLikeReturnTypes = { enabled = true },
              },
            },
          },
        },

        -- SvelteKit
        svelte = {},

        -- Tailwind, ESLint, Emmet for the React/Svelte workflow
        tailwindcss = {},
        eslint = {},
        emmet_language_server = {},

        -- Python: ruff handles linting + import sorting + formatting,
        -- ty handles type checking + language features (hover, goto, completion).
        -- Type-checking rules belong in the project (pyproject.toml [tool.ty] or ty.toml),
        -- so only editor behaviour is configured here.
        ruff = {
          -- Let ty own hover so the two don't fight over docs.
          on_attach = function(client)
            client.server_capabilities.hoverProvider = false
          end,
        },
        ty = {
          settings = {
            ty = {
              diagnosticMode = 'openFilesOnly',
              inlayHints = {
                variableTypes = true,
                callArgumentNames = true,
              },
              completions = {
                autoImport = true,
              },
            },
          },
        },

        -- Odin. Per-project overrides (collections, checker args) go in ols.json;
        -- formatting style goes in odinfmt.json (formatting runs through ols).
        ols = {
          init_options = {
            enable_semantic_tokens = true,
            enable_document_symbols = true,
            enable_hover = true,
            enable_snippets = true,
            enable_procedure_snippet = true,
            enable_references = true,
            enable_format = true,
            enable_auto_import = true,
            enable_fake_methods = true, -- `x.proc()` completion for procs taking x as first arg
            enable_inlay_hints_params = true,
            enable_inlay_hints_default_params = true,
            enable_checker_only_saved = true, -- run `odin check` on save, not every keystroke
            checker_args = '-strict-style -vet',
          },
        },

        lua_ls = {
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
              diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
      }

      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua',
        'prettierd', -- formatter for JS/TS/Svelte/CSS/JSON/YAML/Markdown
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- Neovim 0.11+ native config: merged on top of nvim-lspconfig's defaults.
      for server_name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        vim.lsp.config(server_name, server)
      end

      -- mason-lspconfig v2 ignores `handlers`; enable only the servers listed above so
      -- stray Mason installs (e.g. an old basedpyright) never auto-attach.
      require('mason-lspconfig').setup {
        ensure_installed = {},
        automatic_enable = vim.tbl_keys(servers),
      }
    end,
  },
}
