# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A personal fork of [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) — a single-file Neovim starter config. The entire configuration lives in `init.lua`; optional/example plugins are in `lua/kickstart/plugins/`. User customizations go in `lua/custom/plugins/`.

## Formatting

All Lua files must be formatted with **StyLua**. CI enforces this on PRs to the upstream `nvim-lua/kickstart.nvim` repo only — it does not run on forks.

```sh
stylua .          # format everything
stylua --check .  # check only (what CI runs)
```

StyLua config (`.stylua.toml`): 160-column width, 2-space indentation, single quotes, no call parentheses where optional, `collapse_simple_statement = "Always"`.

## Plugin manager

This config uses **`vim.pack`** — Neovim's built-in plugin manager (not lazy.nvim or packer). Key commands inside Neovim:

- `:lua vim.pack.update(nil, { offline = true })` — inspect plugin state
- `:lua vim.pack.update()` — fetch and apply updates
- `:Mason` — manage LSP servers and tools installed by Mason

Build hooks for plugins (telescope-fzf-native, LuaSnip, nvim-treesitter) are wired in the `PackChanged` autocmd at the top of `init.lua`.

## Structure of `init.lua`

The file is divided into ten numbered `do...end` blocks:

| Section | Contents |
|---------|----------|
| 1 | Options (`vim.o`, `vim.opt`, leader keys) |
| 2 | Keymaps, diagnostic config, basic autocmds |
| 3 | Plugin manager intro, `PackChanged` build hooks |
| 4 | UI plugins: guess-indent, gitsigns, which-key, tokyonight, todo-comments, mini.nvim |
| 5 | Telescope (fuzzy finder) setup and all `<leader>s*` keymaps |
| 6 | LSP: fidget, nvim-lspconfig, Mason, server configs (gopls, pyright, rust_analyzer, lua_ls) |
| 7 | Formatting via conform.nvim (`<leader>f`) |
| 8 | Autocomplete (blink.cmp) and snippets (LuaSnip) |
| 9 | Treesitter: parser auto-install and attach logic |
| 10 | Optional plugin requires: `kickstart.plugins.debug` and `require 'custom.plugins'` are enabled; `indent_line`, `lint`, `autopairs`, `neo-tree`, and gitsigns' recommended keymaps remain commented out |

## Adding plugins

**Built-in optional plugins** (`lua/kickstart/plugins/*.lua`): uncomment the relevant `require` line in Section 10 of `init.lua`.

**Custom plugins**: add files to `lua/custom/plugins/`. The `init.lua` in that directory auto-loads all `*.lua` files in that folder (it follows symlinks). Enable this loader by uncommenting `require 'custom.plugins'` in Section 10.

Each plugin file calls `vim.pack.add { 'https://github.com/...' }` directly — there is no central spec table.

Currently present in `lua/custom/plugins/`: `lazygit.lua` (lazygit.nvim, `<leader>gg`/`<leader>gf`), `markdown-preview.lua` (render-markdown.nvim, `<leader>mp`), and `lightbulb.lua` (nvim-lightbulb — sign-column indicator when a code action, e.g. a Metals import quick-fix, is available at the cursor).

## LSP servers

Servers are declared in the `servers` table in Section 6. Adding a server name there causes Mason to install it automatically and `vim.lsp.enable()` to activate it. Currently active: `gopls` (with `gofumpt`, `staticcheck`, `unusedparams`), `pyright`, `rust_analyzer`, `lua_ls` (formatting disabled in favour of StyLua).

### Scala / nvim-metals

`nvim-metals` is wired separately — it does **not** use the `servers` table or `vim.lsp.enable()`. A `FileType` autocmd (pattern: `scala`, `sbt`) lazily builds a metals config (with blink.cmp capabilities and an `on_attach` keymap handler) and calls `require('metals').initialize_or_attach(metals_config)`. Metals-specific keymaps are bound buffer-locally under `<leader>m` **only when Metals successfully attaches** — they are registered inside `metals_config.on_attach`, not in the `FileType` callback. `java` is intentionally excluded from the pattern to avoid conflicting with jdtls if it is ever added.

`on_attach` also calls `metals.setup_dap()` to register Metals as the nvim-dap adapter (requires `kickstart.plugins.debug` to be loaded first, which it is — enabled in Section 10).

| Key | Action |
|-----|--------|
| `<leader>mc` | Metals commands |
| `<leader>mh` | Hover worksheet |
| `<leader>mi` | Organize imports |
| `<leader>mb` | Build import |
| `<leader>mB` | Build restart |
| `<leader>md` | Doctor |
| `<leader>mt` | Test suite picker |
| `<leader>mT` | Test case picker |
| `<leader>ml` | Load `.vscode/launch.json` and pick a config to run |
| `<F5>` | DAP: start/continue |
| `<F1>`/`<F2>`/`<F3>` | DAP: step into/over/out |
| `<leader>b` | DAP: toggle breakpoint |
| `<F7>` | DAP: toggle UI |

### Debugging (nvim-dap)

`kickstart.plugins.debug` is enabled in Section 10. Right after requiring it, `init.lua` monkey-patches `require('dap.ext.vscode').json_decode` to strip trailing commas before decoding — `.vscode/launch.json` files are JSONC and Neovim's `vim.json.decode` only tolerates comments, not trailing commas, so without this patch a launch.json with a trailing comma fails to load. This patch is global (not Scala-specific), even though `<leader>ml` (load `.vscode/launch.json`) is currently only bound via Metals' `on_attach`.

### Other notable keymaps

- `<C-[>` / `<C-]>` — previous/next buffer (Section 2), added on top of kickstart's default window-focus `<C-h/j/k/l>` maps.
- `<D-b>`, `<D-B>`, `<D-r>`, `<D-i>` — macOS Cmd-based LSP jump keymaps (definition/references/references/implementation) registered alongside the `gr*` LSP keymaps in the `LspAttach` autocmd (Section 6).
- `<A-F12>` — open a terminal in a horizontal split below the current window (Section 2).

## Health check

Run `:checkhealth` inside Neovim to diagnose plugin and dependency issues.
