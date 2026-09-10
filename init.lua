-- Set leader key FIRST (before any plugins)
vim.g.mapleader = ","

-- Bootstrap lazy.nvim plugin manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Load core settings and keymaps first
require('jsolisle')

-- Setup plugins
require("lazy").setup({
  -- Colorscheme
  {
    "Mofiqul/dracula.nvim",
    branch = "main",
    priority = 1000,
    config = function()
      -- Only use Dracula if terminal supports true color
      if vim.opt.termguicolors:get() then
        vim.cmd.colorscheme("dracula")
      else
        -- Fallback to a built-in scheme for SSH
        vim.cmd.colorscheme("slate")
      end
    end,
  },

  -- Fuzzy finder
  {
    'nvim-telescope/telescope.nvim',
    branch = '0.1.x',
    dependencies = {
      { 'nvim-lua/plenary.nvim', branch = 'master' },
    },
    config = function()
      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Find files' })
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Live grep' })
      vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Find buffers' })
      vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Help tags' })
    end,
  },

  -- Treesitter for better syntax highlighting.
  -- Pinned to `main`, whose API has no configs.setup and no auto_install:
  -- parsers are installed explicitly and highlighting is started per buffer.
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "lua", "vim", "vimdoc", "python", "javascript", "typescript", "rust", "go",
      })

      vim.api.nvim_create_autocmd("FileType", {
        desc = "Start treesitter highlighting and indent when a parser exists",
        callback = function(ev)
          local ft = vim.bo[ev.buf].filetype
          local lang = vim.treesitter.language.get_lang(ft) or ft
          -- add() returns true, or nil plus an error when the parser is absent
          local ok, added = pcall(vim.treesitter.language.add, lang)
          if not ok or not added then
            return
          end
          vim.treesitter.start(ev.buf, lang)
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },

  -- LSP Configuration
  {
    "neovim/nvim-lspconfig",
    version = "*",
    dependencies = {
      { "williamboman/mason.nvim", version = "*" },
      { "williamboman/mason-lspconfig.nvim", branch = "main" },
    },
    config = function()
      require("mason").setup()
      -- mason-lspconfig 2.x: automatic_enable replaced automatic_installation.
      -- It enables every installed server, so no per-server setup call is needed.
      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "pyright", "ts_ls", "rust_analyzer" },
        automatic_enable = true,
      })

      -- Server overrides only. nvim-lspconfig supplies the defaults from its
      -- lsp/ directory; require("lspconfig") is deprecated and goes in v3.0.0.
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
          },
        },
      })

      -- LSP keybindings
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to definition" })
          vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = ev.buf, desc = "Hover documentation" })
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = ev.buf, desc = "Rename symbol" })
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = ev.buf, desc = "Code action" })
          vim.keymap.set("n", "gr", vim.lsp.buf.references, { buffer = ev.buf, desc = "Find references" })
        end,
      })
    end,
  },

  -- Autocompletion
  {
    "hrsh7th/nvim-cmp",
    branch = "main",
    dependencies = {
      { "hrsh7th/cmp-nvim-lsp", branch = "main" },
      { "hrsh7th/cmp-buffer", branch = "main" },
      { "hrsh7th/cmp-path", branch = "main" },
      { "L3MON4D3/LuaSnip", version = "*" },
      { "saadparwaiz1/cmp_luasnip", branch = "master" },
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },

  -- Linting
  {
    "mfussenegger/nvim-lint",
    branch = "master",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local lint = require("lint")
      
      -- Configure linters by filetype
      -- Only enable linters if the tool is installed
      lint.linters_by_ft = {
        -- python = { "ruff" },  -- Uncomment after: pip install ruff
        -- javascript = { "eslint_d" },  -- Uncomment after: npm i -g eslint_d
        -- typescript = { "eslint_d" },
        -- lua = { "luacheck" },  -- Uncomment after: sudo apt install luacheck
        -- sh = { "shellcheck" },  -- Uncomment after: sudo apt install shellcheck
      }
      
      -- Auto-lint on save and text change
      vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter", "InsertLeave" }, {
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },

  -- Formatting
  {
    "stevearc/conform.nvim",
    version = "*",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local conform = require("conform")
      
      conform.setup({
        formatters_by_ft = {
          -- python = { "ruff_format" },  -- Uncomment after: pip install ruff
          -- javascript = { "prettier" },  -- Uncomment after: npm i -g prettier
          -- typescript = { "prettier" },
          -- lua = { "stylua" },  -- Uncomment after: cargo install stylua
          -- sh = { "shfmt" },  -- Uncomment after: sudo apt install shfmt
          -- json = { "prettier" },
          -- yaml = { "prettier" },
          -- markdown = { "prettier" },
        },
        -- Disable auto-format on save until you install formatters
        -- format_on_save = {
        --   timeout_ms = 500,
        --   lsp_fallback = true,
        -- },
      })
      
      -- Manual format keymap
      vim.keymap.set({ "n", "v" }, "<leader>mp", function()
        conform.format({
          lsp_fallback = true,
          async = false,
          timeout_ms = 500,
        })
      end, { desc = "Format file or range" })
    end,
  },
})
