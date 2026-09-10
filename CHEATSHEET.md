# Neovim Configuration Cheatsheet

## 📁 File Structure
```
~/.config/nvim/
├── init.lua                    # Main entry point, plugin setup
└── lua/jsolisle/
    ├── init.lua               # Loads set.lua and remap.lua
    ├── set.lua                # All vim options/settings
    └── remap.lua              # All custom keybindings
```

## 🎨 Changing Colorscheme

**Current:** Dracula

**To change:** Edit `init.lua` and replace the colorscheme plugin section with:

**Popular alternatives:**
- **Tokyo Night:** `"folke/tokyonight.nvim"` → `vim.cmd.colorscheme("tokyonight")`
- **Gruvbox:** `"ellisonleao/gruvbox.nvim"` → `vim.cmd.colorscheme("gruvbox")`
- **Nord:** `"shaunsingh/nord.nvim"` → `vim.cmd.colorscheme("nord")`
- **Catppuccin:** `"catppuccin/nvim"` → `vim.cmd.colorscheme("catppuccin-mocha")`

---

## ⌨️ Keybindings

**Leader Key:** `,` (comma)

### File Navigation (Telescope)
| Keymap | Action |
|--------|--------|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep (search text in files) |
| `<leader>fb` | Find buffers |
| `<leader>fh` | Help tags |
| `<leader>pv` | Open file explorer (netrw) |

### Buffer Management
| Keymap | Action |
|--------|--------|
| `<leader>bn` | Next buffer |
| `<leader>bp` | Previous buffer |
| `<leader>bd` | Delete/close buffer |

### Window Navigation
| Keymap | Action |
|--------|--------|
| `Ctrl-h` | Move to left window |
| `Ctrl-j` | Move to lower window |
| `Ctrl-k` | Move to upper window |
| `Ctrl-l` | Move to right window |

### Window Resizing
| Keymap | Action |
|--------|--------|
| `Ctrl-Up` | Increase window height |
| `Ctrl-Down` | Decrease window height |
| `Ctrl-Left` | Decrease window width |
| `Ctrl-Right` | Increase window width |

### Editing & Movement
| Keymap | Action |
|--------|--------|
| `J` (visual) | Move selected lines down |
| `K` (visual) | Move selected lines up |
| `Ctrl-d` | Scroll down half page (centered) |
| `Ctrl-u` | Scroll up half page (centered) |
| `n` | Next search result (centered) |
| `N` | Previous search result (centered) |

### Copy/Paste/Delete
| Keymap | Action |
|--------|--------|
| `<leader>y` | Yank to system clipboard |
| `<leader>Y` | Yank line to system clipboard |
| `<leader>p` (visual) | Paste without losing register |
| `<leader>d` | Delete without yanking |

### Indentation
| Keymap | Action |
|--------|--------|
| `<` (visual) | Decrease indent (stays in visual) |
| `>` (visual) | Increase indent (stays in visual) |

### Utility
| Keymap | Action |
|--------|--------|
| `<leader>w` | Save file |
| `<leader>s` | Replace word under cursor globally |
| `<leader>mp` | Format file or range (manual format) |
| `Esc` | Clear search highlighting |

---

## 🔍 Linting & Formatting

### What's Included
- **nvim-lint** - Automatic linting as you type and save
- **conform.nvim** - Code formatting (auto-formats on save)

### Supported Languages & Tools

| Language | Linter | Formatter | Install Command |
|----------|--------|-----------|-----------------|
| Python | ruff | ruff_format | `pip install ruff` |
| JavaScript/TypeScript | eslint_d | prettier | `npm i -g eslint_d prettier` |
| Lua | luacheck | stylua | `sudo apt install luacheck` + [stylua](https://github.com/JohnnyMorganz/StyLua) |
| Shell | shellcheck | shfmt | `sudo apt install shellcheck shfmt` |
| JSON/YAML/Markdown | - | prettier | `npm i -g prettier` |

### How It Works
- **Automatic linting**: Runs on save, entering a file, and leaving insert mode
- **Automatic formatting**: Runs every time you save a file
- **Manual formatting**: Use `<leader>mp` to format on demand

### Adding New Languages

**To add a linter:**
1. Open `~/.config/nvim/init.lua`
2. Find the `nvim-lint` section
3. Add to `lint.linters_by_ft`:
   ```lua
   rust = { "clippy" },  -- Add your linter
   ```
4. Install the linter on your system

**To add a formatter:**
1. Open `~/.config/nvim/init.lua`
2. Find the `conform.nvim` section
3. Add to `formatters_by_ft`:
   ```lua
   rust = { "rustfmt" },  -- Add your formatter
   ```
4. Install the formatter on your system

### Disabling Auto-Format on Save

If you prefer to format manually only:
1. Open `~/.config/nvim/init.lua`
2. Find the `conform.setup({` section
3. Comment out or remove the `format_on_save` block:
   ```lua
   -- format_on_save = {
   --   timeout_ms = 500,
   --   lsp_fallback = true,
   -- },
   ```
4. Use `<leader>mp` to format manually

### Available Linters & Formatters

**Popular linters:**
- Python: `ruff`, `pylint`, `flake8`, `mypy`
- JavaScript: `eslint`, `eslint_d` (faster)
- Go: `golangcilint`
- Rust: `clippy`

**Popular formatters:**
- Python: `ruff_format`, `black`, `isort`
- JavaScript/TypeScript: `prettier`, `eslint`
- Go: `gofmt`, `goimports`
- Rust: `rustfmt`

Check [nvim-lint supported linters](https://github.com/mfussenegger/nvim-lint#available-linters) and [conform.nvim formatters](https://github.com/stevearc/conform.nvim#formatters) for full lists.

---

## 📝 Important Settings (in set.lua)

| Setting | Value | What it does |
|---------|-------|--------------|
| `relativenumber` | true | Shows relative line numbers |
| `tabstop` | 4 | Tab width is 4 spaces |
| `expandtab` | true | Convert tabs to spaces |
| `wrap` | false | Don't wrap long lines |
| `hlsearch` | false | Don't highlight all search matches |
| `smartcase` | true | Case-insensitive unless uppercase used |
| `scrolloff` | 8 | Keep 8 lines visible above/below cursor |
| `colorcolumn` | 80 | Show column guide at 80 characters |
| `undofile` | true | Persistent undo across sessions |

---

## 🔧 Common Tasks

### Adding a new plugin
1. Open `~/.config/nvim/init.lua`
2. Add plugin in the `require("lazy").setup({` section:
   ```lua
   {
     "username/plugin-name",
     config = function()
       -- plugin configuration here
     end,
   },
   ```
3. Restart Neovim - lazy.nvim auto-installs it

### Adding a new keybinding
1. Open `~/.config/nvim/lua/jsolisle/remap.lua`
2. Add your keymap:
   ```lua
   vim.keymap.set("n", "<leader>x", ":command<CR>", { desc = "Description" })
   ```

### Changing a setting
1. Open `~/.config/nvim/lua/jsolisle/set.lua`
2. Modify or add settings like:
   ```lua
   vim.opt.setting_name = value
   ```

---

## 🚀 Quick Tips

- **After making changes:** Restart Neovim or `:source %` while editing the config file
- **Update plugins:** `:Lazy update`
- **Check plugin status:** `:Lazy`
- **Install more Treesitter parsers:** `:TSInstall <language>`
- **See all keymaps:** `:map` or `:nmap` (normal mode) or `:vmap` (visual mode)

---

## 🆘 Troubleshooting

**Plugins not loading?**
- Run `:Lazy sync` to reinstall all plugins

**Colors look wrong?**
- Make sure `termguicolors` is set: `:set termguicolors?`
- Your terminal must support 24-bit color

**Telescope not finding files?**
- Make sure `fd` or `ripgrep` is installed: `sudo apt install fd-find ripgrep`

**Treesitter syntax broken?**
- Run `:TSUpdate` to update parsers
