-- Line numbers
vim.opt.nu = true
vim.opt.relativenumber = true

-- Indentation
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Line wrapping
vim.opt.wrap = false

-- Search settings
vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Better colors (with SSH-friendly fallback)
if os.getenv("COLORTERM") == "truecolor" or os.getenv("COLORTERM") == "24bit" then
  vim.opt.termguicolors = true
else
  vim.opt.termguicolors = false
end

-- Scrolling
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"

-- Fast update time
vim.opt.updatetime = 50

-- Column guide
vim.opt.colorcolumn = "80"

-- Split behavior
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Better completion
vim.opt.completeopt = "menuone,noselect"

-- Undo history
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true
