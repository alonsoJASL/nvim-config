# Neovim Configuration

Personal Neovim config, loaded from `~/.config/nvim`. Must run on two machines:
a macOS laptop (Neovim 0.12.4, Terminal.app) and an Ubuntu 20.04 workstation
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

- `lazy-lock.json` pins plugin commits. It is the only mechanism keeping the
  two machines identical. Currently it is listed in `.gitignore` and untracked
  (see Known issues).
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

- Leader is `,` (comma), not Space. It is set in `init.lua` before the
  lazy.nvim bootstrap, and again in `remap.lua`.
- Mason installs language servers under `stdpath("data")`, outside this repo.
  Server availability is machine state, not config state.
- `ensure_installed` lists exist in two places with different meanings:
  treesitter parsers and mason LSP server names. They are unrelated.

## Known issues

Open, not yet fixed. Do not treat these as intentional.

- `lazy-lock.json` is in `.gitignore` and is untracked. Plugin versions do not
  sync between machines, which defeats the lockfile.
- `nvim-treesitter` has no `branch` pin, so the installed copy is the `main`
  rewrite, where `require("nvim-treesitter.configs")` does not exist. The
  treesitter `config` block fails at every startup. Verified on macOS 0.12.4:
  no treesitter highlighting or indent is active.
- `CHEATSHEET.md` states the leader key is Space. It is `,`.
- mason-lspconfig 2.x replaced `automatic_installation` with `automatic_enable`,
  which defaults to true. The passed key is ignored, and the explicit
  `setup{}` calls duplicate what `automatic_enable` already does. Verified.
- `require("lspconfig")` prints a deprecation traceback at every startup and
  is removed in nvim-lspconfig v3.0.0. Installed version is v2.6.0. Verified.
- `vim.loop` in the lazy.nvim bootstrap is a deprecated alias of `vim.uv`.
- `init.lua` has no trailing newline.
- `.gitignore` reserves `local.lua` and `*.local.lua` for machine-specific
  overrides, but nothing loads them. There is no per-machine escape hatch yet.

## Session Context

None. No `.claude/last_migration.md` was present at init.
