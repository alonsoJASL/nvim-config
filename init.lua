-- Set leader key FIRST (before any plugins)
vim.g.mapleader = ","

-- Bootstrap lazy.nvim plugin manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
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
    tag = '0.1.5',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Find files' })
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Live grep' })
      vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Find buffers' })
      vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Help tags' })
    end,
  },

  -- Treesitter for better syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "lua", "vim", "vimdoc", "python", "javascript", "typescript", "rust", "go" },
        auto_install = true,
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = false,
        },
        indent = {
          enable = true,
        },
      })
    end,
  },

  -- Linting
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local lint = require("lint")
      
      -- Configure linters by filetype
      lint.linters_by_ft = {
        python = { "ruff" },  -- Fast Python linter (install: pip install ruff)
        javascript = { "eslint_d" },  -- Fast ESLint (install: npm i -g eslint_d)
        typescript = { "eslint_d" },
        lua = { "luacheck" },  -- Lua linter (install: sudo apt install luacheck)
        sh = { "shellcheck" },  -- Shell script linter (install: sudo apt install shellcheck)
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
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local conform = require("conform")
      
      conform.setup({
        formatters_by_ft = {
          python = { "ruff_format" },  -- Fast Python formatter (install: pip install ruff)
          javascript = { "prettier" },  -- Install: npm i -g prettier
          typescript = { "prettier" },
          lua = { "stylua" },  -- Install: cargo install stylua (or download binary)
          sh = { "shfmt" },  -- Install: sudo apt install shfmt
          json = { "prettier" },
          yaml = { "prettier" },
          markdown = { "prettier" },
        },
        format_on_save = {
          timeout_ms = 500,
          lsp_fallback = true,
        },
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
