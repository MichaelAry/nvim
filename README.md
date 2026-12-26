# Neovim · AstroNvim 6

Personal Neovim configuration built on [AstroNvim 6](https://github.com/AstroNvim/AstroNvim) and [lazy.nvim](https://github.com/folke/lazy.nvim). Dark monochrome palette, Russian physical-key layout support in normal mode, LSP, format-on-save, debugging, tests, project build and run tooling, an HTTP client, database UI, and custom workspace utilities.

- Repository: <https://github.com/MichaelAry/nvim>
- Complete shortcut reference: [KEYMAPS.md](KEYMAPS.md)
- Main leader key: `Space`; local leader: `,`

## Features

- **Workspace**: Focus, Zen and Zoom modes, right-side Neo-tree explorer, Oil for text-based file management, home screen with projects and recent files, per-directory sessions.
- **Search and navigation**: Snacks Picker, Flash, Harpoon, Aerial, Trouble, Treesitter context, Grug-far, yank history, smooth scrolling.
- **Editing**: mini.move, mini.ai, mini.surround, mini.align, mini.splitjoin, dial.nvim, text-case.nvim, autoformatting, Neovim 0.13+ multi-cursors.
- **Development**: AstroLSP, Blink completion, DAP debugging, Overseer file/project run and build, Neotest, code coverage.
- **Projects**: automatic detection of Cargo, Go, CMake, Make, Maven, Gradle, .NET, Node.js (npm/pnpm/Yarn/Bun), Python; environment, argument and stdin selection; tasks, repeat and stop process controls.
- **Languages**: Bash, HTML/CSS, JavaScript/TypeScript/JSX/TSX, C/C++, C#, Python, Java, Rust, Go, Lua, Dockerfile, YAML/Compose, JSON/JSONC, TOML, Markdown, SQL, LaTeX.
- **Extras**: Kulala HTTP client, vim-dadbod-ui databases, Markdown and static web previews, VimTeX, Refactoring.nvim, optional hardtime and Obsidian.
- **Git**: LazyGit, Gitsigns with toggleable inline blame, Diffview, line/selection history, worktree management.
- **Appearance**: monochrome `astrodark` theme, English which-key labels, adaptive statusline, ASCII mode without Nerd Fonts.

## Requirements

- **Neovim 0.12+**. AstroNvim 6 supports 0.11+, but the pinned `nvim-treesitter` branch requires 0.12. Multi-cursors require Neovim 0.13+.
- **Git**, a C compiler, `tar`, `curl`, `ripgrep` for plugins, Treesitter and search.
- **Node.js with npm**, **Python**, **Go**, **Rust** (with `rustfmt` and `rust-src`), **JDK**, **.NET SDK** for the corresponding languages and tools.
- **Nerd Font** recommended for icons. Without one, start with `NVIM_ASCII=1 nvim`.
- **Firefox** for web debugging; **pdflatex** for LaTeX.

Plugins and tools are installed by lazy.nvim and Mason. Larger SDKs live outside Git in `~/.local/share/nvim/sdk` and are added to Neovim's environment by [lua/core/toolchains.lua](lua/core/toolchains.lua).

## Installation

### Install script

```bash
git clone https://github.com/MichaelAry/nvim.git ~/.config/nvim
cd ~/.config/nvim
scripts/install.sh --profile full
```

The script checks the Neovim version and system dependencies, backs up an existing configuration, copies files, and after confirmation runs `:Lazy restore` and `:MasonToolsInstallSync`. It does not install system packages automatically. Useful flags: `--dry-run`, `--yes`, `--skip-mason`, `--target DIR`.

### Manual installation

```bash
git clone https://github.com/MichaelAry/nvim.git ~/.config/nvim
nvim
```

On first start lazy.nvim bootstraps itself and installs plugins. Then run inside Neovim:

```vim
:Lazy restore
:MasonToolsInstall
:checkhealth
:checkhealth vim.lsp
:ConfigHealth
```

### Local SDKs

These directories are not part of Git and must be copied or installed separately:

| Path under `~/.local/share/nvim/sdk` | Purpose |
| --- | --- |
| `bin/` | LazyGit, cargo-nextest and other local binaries |
| `node/node_modules/.bin/` | `tsx`, TypeScript |
| `jdk/` | JDK for Java and JDT LS |
| `dotnet/` | .NET SDK for C# and debugging |
| `jdtls/` | Local Eclipse JDT LS build |
| `latexindent/lib/` | Compatible `libcrypt` for Fedora |

## Profiles and local settings

Choose a profile with `NVIM_PROFILE` or in the local file `lua/local.lua` (ignored by Git; example in [lua/local.lua.example](lua/local.lua.example)).

| Profile | Mason tool set |
| --- | --- |
| `minimal` | Lua, Bash, JSON/YAML/TOML, Treesitter |
| `web` | `minimal` + HTML/CSS/JS/TS, ESLint, Biome, Prettier, Firefox/JS DAP |
| `systems` | `minimal` + C/C++, Rust, Go, Clang/CodeLLDB/Delve, cargo-nextest |
| `backend` | `minimal` + Python, Java, C#, Go, SQL, Docker, matching DAP adapters |
| `full` | everything above plus Markdown and LaTeX |

```lua
-- lua/local.lua
return {
  profile = "full",
  ui = { auto_resize_windows = true, rainbow_delimiters = true },
  features = { http = true, database = true, markdown = true, latex = true },
  optional = { hardtime = false, obsidian = false },
  backups = { keep = 15 },
}
```

## Repository layout

| Path | Purpose |
| --- | --- |
| [init.lua](init.lua) | Entry point: lazy.nvim bootstrap, `core.toolchains`, `lazy_setup`, `polish` |
| [lua/config.lua](lua/config.lua) | Loads the active profile and user settings |
| [lua/core/profiles.lua](lua/core/profiles.lua) | Profiles, tool groups and defaults |
| [lua/core/toolchains.lua](lua/core/toolchains.lua) | Local SDK paths and environment |
| [lua/core/health.lua](lua/core/health.lua) | `:ConfigHealth` and `:ConfigInfo` commands |
| [lua/languages/](lua/languages/) | Per-language LSP and parser settings |
| [lua/ui/palette.lua](lua/ui/palette.lua) | Monochrome palette and terminal colors |
| [lua/plugins/](lua/plugins/) | Plugin specs and keymap groups |
| [lua/plugins/editor.lua](lua/plugins/editor.lua) | mini.move, dial, text-case, mini.ai, Oil, rainbow-delimiters, render-markdown, Trouble, refactoring |
| [lua/plugins/tools.lua](lua/plugins/tools.lua) | Kulala, vim-dadbod, VimTeX, Markdown Preview, coverage |
| [lua/plugins/shortcuts.lua](lua/plugins/shortcuts.lua) | User-defined shortcuts and command groups |
| [lua/plugins/interface.lua](lua/plugins/interface.lua) | Dashboard, statusline, Neo-tree, notifications |
| [lua/plugins/astrocore.lua](lua/plugins/astrocore.lua) | Options, diagnostics, autocmds and shared keys |
| [lua/plugins/astrolsp.lua](lua/plugins/astrolsp.lua) | LSP configuration assembled from language modules and formatting |
| [lua/plugins/astroui.lua](lua/plugins/astroui.lua) | Theme and highlights for rainbow-delimiters, render-markdown, Trouble |
| [lua/workbench/run.lua](lua/workbench/run.lua) | Current-file runner, arguments, env, stdin, Overseer tasks |
| [lua/workbench/build.lua](lua/workbench/build.lua) | Project detection and run/build/check/test/clean/clippy/asan actions |
| [lua/workbench/projects.lua](lua/workbench/projects.lua) | Favorite and recent projects, sessions, info, terminal |
| [lua/workbench/backup.lua](lua/workbench/backup.lua) | Configuration backups and restore |
| [lua/workbench/edit.lua](lua/workbench/edit.lua) | Line duplication, dial, text case |
| [lua/workbench/python.lua](lua/workbench/python.lua) | Python environment discovery/selection and LSP restart |
| [lua/workbench/git.lua](lua/workbench/git.lua) | Worktrees, branch comparison, line history |
| [lua/workbench/web.lua](lua/workbench/web.lua) | Static web preview server |
| [lua/workbench/mode.lua](lua/workbench/mode.lua) | Focus, Zen and Zoom |
| [lua/workbench/session.lua](lua/workbench/session.lua) | Session restore |
| [lua/workbench/history.lua](lua/workbench/history.lua) | Recent yank history |
| [lua/workbench/labels.lua](lua/workbench/labels.lua) | English which-key labels |
| [scripts/install.sh](scripts/install.sh) | Machine setup script |
| [scripts/generate-keymaps.lua](scripts/generate-keymaps.lua) | Generates `KEYMAPS.generated.md` from an active session |
| [scripts/check-keymaps.lua](scripts/check-keymaps.lua) | Verifies that global leader mappings are documented in `KEYMAPS.md` |
| [KEYMAPS.md](KEYMAPS.md) | Complete shortcut reference |
| `.gitignore` | Excludes `lua/local.lua`, secrets, backups and agent notes |

## How it works

### Startup

1. `init.lua` ensures lazy.nvim is available.
2. `core/toolchains.lua` adds local SDKs to Neovim's environment.
3. `core/profiles.lua` merges the active profile and `lua/local.lua`.
4. `lazy_setup.lua` loads AstroNvim 6, community specs and local plugins.
5. `polish.lua` sets filetypes, layout, autocmds, backups and commands.

### Layout and leader keys

- `Space` is the main leader; press it and wait for which-key labels.
- `,` is the local leader, used by Diffview and VimTeX.
- `Space ?` searches all keymaps; `Space f k` opens keymaps in a picker.
- In normal mode Russian letters map to physical QWERTY positions; typing leaves the keyboard layout unchanged.

### Focus, Zen and Zoom

- `Space Z` — **Focus**: centers content up to 104 columns, wraps long lines and hides numbers, signs and indent guides.
- `Space z` or `Space u Z` — **Zen**: also disables diagnostics, completion, automatic signature help, inlay hints, CodeLens and context.
- `Space u z` — **Zoom**: maximizes the window while keeping numbers and appearance.
- Repeat the shortcut or run `:close`. Formatting on save still works in Zen.

### Editing

- `mini.move` — `Alt-h/j/k/l` moves lines or selections; `Alt-d` / `Alt-Shift-d` duplicate downward/upward.
- `dial.nvim` — `Ctrl-a` / `Ctrl-x` adjust numbers, hex, dates, versions, `true/false`, `yes/no`, `on/off`.
- `text-case.nvim` — `Space v c/p/s/k/u/l/t` transforms a word or selection into camelCase, PascalCase, snake_case, kebab-case, UPPER_CASE, lowercase or Title Case.
- `mini.ai` extends text objects; `mini.surround` provides `gsa/gsd/gsr`; `mini.align` — `Space a a/aA`; `mini.splitjoin` — `gS`.
- `Space /` toggles a line/selection comment. `Space y y` pastes from yank history.
- `-` opens the current directory in Oil.
- `render-markdown.nvim` is enabled for Markdown; `:MarkdownPreview` opens a browser preview (`Space r m` toggles it).

### LSP and formatting

- Language servers are configured through AstroLSP; per-language settings live in `lua/languages/`.
- Format on save is skipped for large files: thresholds are **1 MiB**, **30,000 lines**, and very long lines. Timeout is 2500 ms.
- Built-in formatting is disabled for servers that duplicate external formatters: `lua_ls`, `bashls`, `ts_ls`, `html`, `cssls`, `jsonls`, `yamlls`, `docker_compose_language_service`, `pyright`, `biome`.
- Formatters: StyLua, shfmt, Prettier, Ruff, clangd + clang-format, rustfmt, gofumpt, Taplo, latexindent.
- `Space l f` formats a file or selection; `Space l o` organizes imports; `Space l p` selects a Python interpreter and restarts `pyright`/`ruff`.
- `Space l e`, `Space l v`, `Space l n` extract a function, extract a variable and inline a variable via Refactoring.nvim.

### Running, building and projects

- `F8` or `Space r r` saves and runs the current file; `Space r R` runs with arguments.
- `Shift-F8` runs the current project; `Space r B` builds it, `Space r b` builds/checks the current file, `Space r c` cleans, `Space r k` runs Clippy, `Space r A` builds CMake with ASan/UBSan.
- `Ctrl-F8` or `Space r l` repeats the last Overseer task; `Space r s` stops running processes; `Space r o` opens the last output.
- `Space r e` selects a `.env` file for tasks; `Space r i` selects a stdin file.
- `Space r p`, `Space r t`, `Space r a` choose, list and act on Overseer tasks.
- `Space r w` starts a static site preview via `live-server` (or `python3 -m http.server`); `Space r m` toggles Markdown preview.
- Projects: `Space P p` pick, `Space P r` recent/favorites, `Space P a/d` favorite, `Space P s` save session, `Space P c` close, `Space P i` info, `Space P t` project terminal.
- Detection markers: `.csproj/.sln/.slnx`, `Cargo.toml`, `go.mod`, `pom.xml`, `build.gradle*`, `CMakeLists.txt`, `Makefile`, `package.json`, `pyproject.toml`/`requirements.txt`/`manage.py`.
- Python environments are discovered in `.venv`, `venv`, then `VIRTUAL_ENV`/`CONDA_PREFIX`; a selection can be saved per project.
- C/C++ uses C17/C++20 with debug symbols; CodeLLDB checks whether the cached binary is stale and offers to rebuild it.
- For C#, open a project inside a solution; Rust uses Cargo and `cargo nextest run` when `cargo-nextest` is available.

### Debugging and tests

- `F5` / `F9` / `F10` / `F11` and `Space d ...` control DAP; `Space d E` evaluates an expression or selection.
- Adapters: CodeLLDB, Python debugpy, Delve, netcoredbg, js-debug-adapter, bash-debug-adapter, Firefox debug adapter, Java debug adapter.
- Neotest: `Space T n` nearest test, `Space T f` file, `Space T a` all project tests, `Space T d` debug test, `Space T w` watch, `Space T l` repeat, `Space T s` summary, `Space T o` output, `Space T x` stop, `Space T c` coverage.
- Adapters: Python, Go, Rust, .NET, Vitest, Jest. Coverage uses `nvim-coverage` when the test environment produces coverage data.

### Git and services

- `Space g g` opens LazyGit. `Space g B` toggles inline line blame, `Space g a` shows line/selection history, `Space g w`/`Space g W` manage worktrees, `Space g v` compares with a branch.
- `Space g D` / `Space g H` / `Space g X` control Diffview.
- `Space H r/a/l/e/o` — Kulala: run request under cursor, run all requests, replay, environment manager, response headers.
- `Space D` — vim-dadbod-ui; `sqlite3`, `psql` and `mysql` clients are checked by `:ConfigHealth`.
- `Space x t` — Trouble diagnostics; `Space x d` / `Space x D` — buffer/project diagnostics pickers.

### Interface and performance

- Palette is centralized in `lua/ui/palette.lua`; terminal, rainbow-delimiters, render-markdown, Trouble and Kulala use monochrome colors.
- The dashboard shows projects, recent files and startup time.
- Notifications auto-dismiss after 2.5 seconds; smooth scrolling, current-scope highlight and optional window auto-resize are enabled.
- Focus/Zen disable heavy features; large files skip Treesitter and LSP-heavy work.
- `Space p p` opens the startup profile; heavy plugins load on `VeryLazy`, `ft` or commands to stay fast at startup.

## Languages and tools

| Languages / files | Server | Formatter | Run / debug / tests |
| --- | --- | --- | --- |
| Shell (`sh`, Bash) | bash-language-server, ShellCheck | shfmt | `bash file`, bash-debug-adapter |
| HTML, CSS | HTML/CSS LS, Emmet | Prettier | Browser / `WebPreview` / Firefox DAP |
| JS, TS, JSX, TSX | typescript-language-server, ESLint, Biome | Prettier | Node / tsx, js-debug-adapter; Neotest Vitest/Jest |
| C, C++ | clangd | clangd + clang-format | C17/C++20, CodeLLDB, CMake ASan/UBSan |
| C# | csharp-ls | csharp-ls | `dotnet run/build/test`, netcoredbg; Neotest .NET |
| Python | Pyright, Ruff | Ruff | selected Python, debugpy; Neotest Python; pytest |
| Java | Eclipse JDT LS | JDT LS | `java`/`javac`, Maven/Gradle, java-debug-adapter |
| Rust | rust-analyzer | rustfmt | `cargo run/build/test/clippy`, cargo-nextest, CodeLLDB |
| Go | gopls | gopls + gofumpt | `go run/build/test/vet`, delve; Neotest Go |
| Lua | lua-language-server | StyLua | — |
| Dockerfile | dockerls | dockerls | — |
| YAML, Docker Compose | yamlls, Compose LS | Prettier | — |
| JSON/JSONC | jsonls | Prettier | — |
| TOML | Taplo | Taplo | — |
| Markdown | Marksman | Prettier | render-markdown, Markdown Preview |
| SQL | sqls | sqls | vim-dadbod-ui |
| LaTeX | TexLab | latexindent | VimTeX, pdflatex/latexmk |

## Commands

| Command | Purpose |
| --- | --- |
| `:ConfigHealth` | Check environment, SDKs, features and documentation |
| `:ConfigInfo` | Show profile, Neovim version and config path |
| `:ConfigBackup` | Create a configuration archive |
| `:ConfigBackups` | List configuration archives |
| `:ConfigRestore [archive]` | Restore a configuration archive with confirmation and a safety copy |
| `:Lazy`, `:Lazy sync`, `:Lazy update`, `:Lazy restore` | Plugin management |
| `:Mason`, `:MasonToolsInstall` | Tool management |
| `:RunProject`, `:BuildProject`, `:CheckProject`, `:TestProject`, `:CleanProject`, `:ProjectInfo` | Project actions |
| `:ProjectPick`, `:ProjectRecent`, `:ProjectFavorite`, `:ProjectSaveSession`, `:ProjectClose`, `:ProjectTerminal` | Project management |
| `:PythonSelectEnv` | Select Python environment |
| `:WebPreview`, `:WebPreviewStop` | Static site preview |
| `:MarkdownPreview`, `:MarkdownPreviewToggle`, `:MarkdownPreviewStop` | Markdown browser preview |
| `:checkhealth`, `:checkhealth vim.lsp` | Neovim and LSP diagnostics |

## Maintenance and recovery

- Backups live in `~/.local/state/nvim/config-backups/`; the last 15 are kept, while `prerestore-*` safety copies are not pruned automatically.
- Archives are created before `:Lazy update`, `:Lazy sync`, before restore, and via `Space p B` / `:ConfigBackup`.
- Restore manually by extracting an archive or run `:ConfigRestore`, then `:Lazy restore`.
- `scripts/generate-keymaps.lua` generates `KEYMAPS.generated.md` from an active session; `scripts/check-keymaps.lua` verifies `KEYMAPS.md` coverage.

```bash
NVIM_NO_RESTORE=1 nvim --headless -u init.lua \
  -c "luafile scripts/generate-keymaps.lua" -c "qa!"
NVIM_NO_RESTORE=1 nvim --headless -u init.lua \
  -c "luafile scripts/check-keymaps.lua" -c "qa!"
```

## Environment variables

| Variable | Effect |
| --- | --- |
| `NVIM_PROFILE` | Profile: `minimal`, `web`, `systems`, `backend`, `full` |
| `NVIM_ASCII=1` | Text icons instead of Nerd Font icons |
| `NVIM_DISCORD=1` | Enable Discord presence |
| `NVIM_NO_RESTORE=1` | Do not restore the directory session at startup |
| `OBSIDIAN_VAULT` | Notes directory for optional Obsidian |
| `LAZY` | Override the lazy.nvim path |

## Optional plugins

`hardtime.nvim` and `obsidian.nvim` are disabled by default. Enable them in `lua/local.lua`:

```lua
return {
  optional = { hardtime = true, obsidian = true },
}
```

`presence.nvim` is enabled with `NVIM_DISCORD=1`.
