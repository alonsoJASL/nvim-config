# Neovim Configuration

Personal Neovim config, loaded from `~/.config/nvim`. Must run on two machines:
a macOS laptop (Neovim 0.12.5, Terminal.app) and an Ubuntu 20.04 workstation
(Neovim 0.13.0-dev, kitty or gnome-terminal). Portability is the primary
constraint: one config, two Neovim versions.

## Layout

- `init.lua` -- leader key, lazy.nvim bootstrap, and the full plugin spec.
  Every plugin `config` function lives here; there is no `lua/plugins/` split.
- `lua/jsolisle/set.lua` -- vim options only.
- `lua/jsolisle/remap.lua` -- non-plugin keymaps only. Plugin keymaps stay
  inside their plugin `config` block in `init.lua`.
- `CHEATSHEET.md` -- user-facing keymap reference. Hand-maintained, so it
  drifts. Update it in the same change as any keymap edit.

## Running and checking

There is no test or build step. Verification is manual:

- `nvim --headless "+Lazy! sync" +qa` -- install/update plugins non-interactively.
- `nvim --headless "+checkhealth" +qa` -- surfaces missing external tools.
- `nvim -u init.lua` -- start with this config explicitly.
- `nvim --clean` -- start with no config, to confirm a fault is ours.
- `:Lazy`, `:Mason`, `:checkhealth`, `:LspInfo` for interactive inspection.

After editing plugin specs, always run a headless start on both machines
before committing. A broken `init.lua` makes the editor unusable.

## Cross-machine rules

- `lazy-lock.json` stays untracked on purpose. Plugin versions are pinned in
  the spec instead, where a diff is reviewable: every plugin carries either a
  `branch` or a `version`. Never add a plugin without one. This is weaker than
  a lockfile -- it pins a range, not a commit, so the two machines can land on
  different commits within one tag -- and it is a deliberate trade.
- `version = "*"` suits only four plugins, whose tags are current:
  `nvim-lspconfig`, `conform.nvim`, `mason.nvim`, `LuaSnip`. Everything else is
  branch-pinned. Do not set a global `defaults = { version = "*" }`: it would
  pull `nvim-treesitter` back to the master-era `v0.10.0` and `nvim-cmp` to the
  abandoned `v0.0.2`, and `plenary.nvim`'s newest tag is from 2023.
- `nvim-treesitter` `main` shells out to a `tree-sitter` CLI binary to build
  parsers; `master` used `cc`. The CLI is a per-machine install and is a
  separate package from the library: `brew install tree-sitter-cli` on macOS,
  `cargo install tree-sitter-cli` on Ubuntu 20.04, whose apt has no usable
  version. Without it, parsers fail to build and highlighting is silently off.
- Never hardcode an absolute path or a package manager. `set.lua` uses
  `os.getenv("HOME")`; `apt`, `brew`, `pip` and `cargo` differ per machine, so
  external tools are named in comments, never installed by the config.
- Linter and formatter entries in `nvim-lint` and `conform.nvim` are commented
  out on purpose: an entry naming a tool that is absent produces an error on
  every save. Uncomment only after the tool is installed on both machines.
- Colour depends on the terminal. `set.lua` enables `termguicolors` only when
  `COLORTERM` is `truecolor` or `24bit`; otherwise `init.lua` falls back from
  Dracula to the built-in `slate`. Terminal.app and some tmux setups do not
  set `COLORTERM`, so the same config looks different per machine by design.

## Conventions

- Leader is `,` (comma), not Space. It is set only in `init.lua`, before the
  lazy.nvim bootstrap, because plugin specs capture it at load time.
- Mason installs language servers under `stdpath("data")`, outside this repo.
  Server availability is machine state, not config state.
- Parser and server lists are unrelated: treesitter parsers are the argument
  to `require("nvim-treesitter").install(...)`, mason servers are
  `ensure_installed`.
- LSP uses `vim.lsp.config` and mason-lspconfig's `automatic_enable`. Do not
  reintroduce `require("lspconfig").<server>.setup{}`: it is deprecated and
  goes away in nvim-lspconfig v3.0.0.

## Known issues

- A failed parser build is invisible at startup. `install()` returns false and
  logs, but nothing is raised, so missing highlighting looks like a config
  fault. Check `stdpath("data")/site/parser` before debugging elsewhere.
- `.gitignore` reserves `local.lua` and `*.local.lua` for machine-specific
  overrides, but nothing loads them. There is no per-machine escape hatch yet.
- Ubuntu 20.04 ships node too old for Mason's `pyright` and `ts_ls`, and glibc
  2.31 may be too old for some Mason binaries. Unverified; `:checkhealth mason`
  on the workstation would settle it.

## Session Context

Fixed on 2026-09-10: treesitter migrated to the `main` API, LSP moved off the
deprecated lspconfig framework, and every plugin given a branch or version pin.
Verified on macOS 0.12.5 only. The Ubuntu 20.04 workstation still needs
`cargo install tree-sitter-cli`, a `:Lazy sync`, and a headless start.
