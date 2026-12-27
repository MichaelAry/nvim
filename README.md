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
- **Web (JS/TS)**: TypeScript LSP tuned for detailed completion and hover docs, signature help, Tailwind CSS and Emmet LSPs, JSDoc generation, npm version hints, color previews, DevDocs/MDN lookup, SchemaStore validation, TypeScript error translations, and web snippets.
- **Projects**: automatic detection of Cargo, Go, CMake, Make, Maven, Gradle, .NET, Node.js (npm/pnpm/Yarn/Bun), Python; environment, argument and stdin selection; tasks, repeat and stop process controls.
- **Languages**: Bash, HTML/CSS, JavaScript/TypeScript/JSX/TSX, C/C++, C#, Python, Java, Rust, Go, Lua, Dockerfile, YAML/Compose, JSON/JSONC, TOML, Markdown, SQL, LaTeX.
- **Extras**: Kulala HTTP client, vim-dadbod-ui databases, Markdown and web previews with dev-server detection, VimTeX, Refactoring.nvim, optional hardtime and Obsidian.
- **Integrated study workspace** ([Russian documentation](docs/nvim-workspace.md)): embedded graphical browser (shoji via Docker) and text browser (lynx/w3m/elinks), graphical PDF reader with Poppler caching/bookmarks/search/text/dark modes, image viewer with inline Markdown images and math, safe read-only document previews (DOCX/ODT/RTF/EPUB via pandoc), Obsidian vault navigation, LaTeX PDF refresh, and four workspace layouts under the `Space s` prefix.
- **Git**: LazyGit, Gitsigns with toggleable inline blame, Diffview, line/selection history, worktree management.
- **Appearance**: monochrome `astrodark` theme, English which-key labels, adaptive statusline, ASCII mode without Nerd Fonts.

## Requirements

- **Neovim 0.12+**. AstroNvim 6 supports 0.11+, but the pinned `nvim-treesitter` branch requires 0.12. Multi-cursors require Neovim 0.13+.
- **Git**, a C compiler, `tar`, `curl`, `ripgrep` for plugins, Treesitter and search.
- **Node.js with npm**, **Python**, **Go**, **Rust** (with `rustfmt` and `rust-src`), **JDK**, **.NET SDK** for the corresponding languages and tools.
- **Nerd Font** recommended for icons. Without one, start with `NVIM_ASCII=1 nvim`.
- **Firefox** for web debugging; **pdflatex** and a TeX Live installation for LaTeX.
- **Browser** for MDN search and Markdown/DevDocs previews; **internet access** on first use of `npx live-server` or `:DevdocsInstall`.
- **Workspace viewer tools**: `kitty`/Ghostty and Docker (image `shoji:0.4.0`) for the graphical browser; `lynx`/`w3m`/`elinks` for the text browser; Poppler (`pdftoppm`, `pdftotext`, `pdfinfo`, `pdftohtml`), ImageMagick and Ghostscript for PDF/images; `pandoc` for office document previews; user-local `latexmk` for LaTeX (the fallback is `pdflatex`). See [docs/nvim-workspace.md](docs/nvim-workspace.md).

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
| `web` | `minimal` + HTML/CSS/JS/TS, Tailwind CSS, Emmet, ESLint, Biome, Prettier, Firefox/JS DAP |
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
| [lua/plugins/web.lua](lua/plugins/web.lua) | SchemaStore, TypeScript error translation, Neogen, package-info, nvim-emmet, nvim-devdocs |
| [lua/plugins/completion.lua](lua/plugins/completion.lua) | Blink completion, large documentation window, signature help and ghost text |
| [lua/languages/web.lua](lua/languages/web.lua) | TypeScript, Tailwind CSS and Emmet LSP settings |
| [lua/snippets/web.lua](lua/snippets/web.lua) | Shared JavaScript/TypeScript and React snippet definitions |
| [luasnippets/](luasnippets/) | Per-filetype LuaSnip collections for JS, TS, JSX and TSX |
| [lua/plugins/shortcuts.lua](lua/plugins/shortcuts.lua) | User-defined shortcuts and command groups |
| [lua/plugins/interface.lua](lua/plugins/interface.lua) | Dashboard, statusline, Neo-tree, notifications |
| [lua/plugins/astrocore.lua](lua/plugins/astrocore.lua) | Options, diagnostics, autocmds and shared keys |
| [lua/plugins/astrolsp.lua](lua/plugins/astrolsp.lua) | LSP configuration assembled from language modules and formatting |
| [lua/plugins/browser.lua](lua/plugins/browser.lua) | shoji graphical browser lazy spec |
| [lua/plugins/pdf.lua](lua/plugins/pdf.lua) | pdfreader.nvim lazy spec and integration setup |
| [lua/plugins/workspace.lua](lua/plugins/workspace.lua) | `<Leader>s` workspace mappings |
| [lua/workspace/](lua/workspace/) | Browser, PDF, documents, images, LaTeX, layouts, commands, health |
| [autoload/vimtex/view/workspace.vim](autoload/vimtex/view/workspace.vim) | VimTeX viewer adapter for the integrated PDF reader |
| [scripts/shoji-container/Dockerfile](scripts/shoji-container/Dockerfile) | Reproducible container image build for shoji |
| [scripts/shoji-launcher.sh](scripts/shoji-launcher.sh) | Launcher installed as `~/.local/bin/shoji` |
| [docs/nvim-workspace.md](docs/nvim-workspace.md) | Russian guide to the integrated workspace |
| [lua/plugins/astroui.lua](lua/plugins/astroui.lua) | Theme, color highlighting and highlights for rainbow-delimiters, render-markdown, Trouble |
| [lua/workbench/run.lua](lua/workbench/run.lua) | Current-file runner, arguments, env, stdin, Overseer tasks |
| [lua/workbench/build.lua](lua/workbench/build.lua) | Project detection and run/build/check/test/clean/clippy/asan actions |
| [lua/workbench/projects.lua](lua/workbench/projects.lua) | Favorite and recent projects, sessions, info, terminal |
| [lua/workbench/backup.lua](lua/workbench/backup.lua) | Configuration backups and restore |
| [lua/workbench/edit.lua](lua/workbench/edit.lua) | Line duplication, dial, text case |
| [lua/workbench/python.lua](lua/workbench/python.lua) | Python environment discovery/selection and LSP restart |
| [lua/workbench/git.lua](lua/workbench/git.lua) | Worktrees, branch comparison, line history |
| [lua/workbench/web.lua](lua/workbench/web.lua) | Web preview with project dev-server detection, open/restart/stop lifecycle |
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
- `Space l j` generates JSDoc/TSDoc with Neogen; `Space l m` searches MDN for the word under the cursor; `Space l b` opens the DevDocs reference for the current filetype.

### Web development

- `blink.cmp` opens 16 completion rows and a larger documentation window (up to 112×30, delay 60 ms), preselects the first item without auto-inserting, shows ghost text, and provides signature help with a scrollable documentation pane.
- TypeScript LSP (`ts_ls`) enables snippet completions, auto-imports, import completions, optional chaining completions, JSDoc display, function-call completion snippets, and includes function parameter inlay hints when hints are toggled on. Hover length is raised to 2000 characters.
- Tailwind CSS LSP runs for HTML, CSS, JS, TS, JSX and TSX with class validation and diagnostics. Emmet LSP runs for HTML/CSS/JSX/TSX; `Space l E` wraps a node or visual selection with an Emmet abbreviation.
- `package.json` gets asynchronous npm version hints; `Space l P` forces a refresh. `nvim-highlight-colors` previews HEX/RGB/HSL, CSS variables and Tailwind colors inline (`Space u M` toggles), and `SchemaStore.nvim` validates JSON/YAML files against catalog schemas.
- TypeScript diagnostics are translated into readable explanations by `ts-error-translator.nvim`. Neogen inserts JSDoc/TSDoc templates with LuaSnip fields.
- DevDocs can be installed and updated offline, for example `:DevdocsInstall javascript node react typescript html css`. `Space l b` opens the current documentation in a floating window; `:DevdocsOpen` opens the picker.
- Built-in web snippets include `clg`, `cer`, `ctb`, `ael`, `afn`, `asfn`, `fetch`, `express`, `ust`, `uef`, `urf` and `tc`; friendly-snippets continues to supply `qs`, `qsa`, `rfc`, JSX and other common patterns.
- Use the profile's web Mason group when working only on frontend projects: `NVIM_PROFILE=web nvim`.

### Running, building and projects

- `F8` or `Space r r` saves and runs the current file; `Space r R` runs with arguments.
- `Shift-F8` runs the current project; `Space r B` builds it, `Space r b` builds/checks the current file, `Space r c` cleans, `Space r k` runs Clippy, `Space r A` builds CMake with ASan/UBSan.
- `Ctrl-F8` or `Space r l` repeats the last Overseer task; `Space r s` stops running processes; `Space r o` opens the last output.
- `Space r e` selects a `.env` file for tasks; `Space r i` selects a stdin file.
- `Space r p`, `Space r t`, `Space r a` choose, list and act on Overseer tasks.
- `Space r w` starts the web preview. A `package.json` `dev`/`start`/`serve` script runs first (`npm run dev`-style via the detected package manager) and the browser opens when the port responds; Vite defaults to 5173, Next/React Scripts to 3000, Astro to 4321, webpack to 8080, and `--port` in the script is honored. Without a project script, `live-server` via `npx`/PATH is used, falling back to `python3 -m http.server`. `Space r W` stops it, `Space r v` reopens the URL and `Space r V` restarts it. `Space r m` toggles Markdown preview.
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
| HTML, CSS | HTML/CSS LS, Tailwind CSS, Emmet | Prettier | Browser / `WebPreview` / Firefox DAP |
| JS, TS, JSX, TSX | typescript-language-server, Tailwind CSS, Emmet, ESLint, Biome | Prettier | Node / tsx, js-debug-adapter; Neotest Vitest/Jest |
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
| `:WebPreview`, `:WebPreviewStop`, `:WebPreviewOpen`, `:WebPreviewRestart` | Start, stop, open or restart web preview |
| `:DevdocsInstall`, `:DevdocsUpdate`, `:DevdocsUpdateAll` | Install or update offline DevDocs references |
| `:DevdocsOpen`, `:DevdocsOpenCurrentFloat` | Open the DevDocs picker or current filetype reference |
| `:PackageInfoShowForce`, `:PackageInfoToggle` | Refresh or toggle npm dependency version hints |
| `:Neogen` | Generate a JSDoc/TSDoc annotation |
| `:HighlightColors Toggle` | Toggle inline color previews |
| `:MarkdownPreview`, `:MarkdownPreviewToggle`, `:MarkdownPreviewStop` | Markdown browser preview |
| `:checkhealth`, `:checkhealth workspace`, `:checkhealth vim.lsp` | Neovim, workspace and LSP diagnostics |
| `:Browser [url]`, `:BrowserSplit`, `:BrowserVSplit`, `:BrowserTab`, `:BrowserText`, `:BrowserGUI`, `:BrowserExternal`, `:BrowserSearch`, `:BrowserOpenUnderCursor`, `:BrowserLocalhost [port]`, `:BrowserReload`, `:BrowserBack`, `:BrowserForward`, `:BrowserClose` | Integrated browser |
| `:PdfOpen [file]`, `:PdfSplit`, `:PdfVSplit`, `:PdfTab`, `:PdfNext`, `:PdfPrev`, `:PdfFirst`, `:PdfLast`, `:PdfPage [n]`, `:PdfZoomIn`, `:PdfZoomOut`, `:PdfZoomReset`, `:PdfDark`, `:PdfLight`, `:PdfText`, `:PdfSearch [query]`, `:PdfBookmark [comment]`, `:PdfBookmarks`, `:PdfToc`, `:PdfRecent`, `:PdfExternal [file]`, `:PdfClose` | Integrated PDF reader |
| `:DocumentOpen [file]`, `:DocumentPreview [file]`, `:DocumentExternal [file]` | Document viewing and read-only previews |
| `:ImageOpen [file]`, `:ImageVSplit`, `:ImageHSplit`, `:ImageTab`, `:ImageExternal [file]`, `:ImageZoomIn`, `:ImageZoomOut`, `:ImageZoomReset`, `:ImageFit`, `:ImageClose` | Image viewer |
| `:StudyWorkspace [notes] [pdf]`, `:ResearchWorkspace [notes] [url]`, `:DevWorkspace [source] [url]`, `:LatexWorkspace [tex]` | Workspace layouts |

## Maintenance and recovery

- Backups live in `~/.local/state/nvim/config-backups/`; the last 15 are kept, while `prerestore-*` safety copies are not pruned automatically.
- The workspace extension backup is stored separately in `~/.local/state/nvim/workspace-backups/20261227-201106/` with `manifest.txt` and exact rollback commands in [docs/nvim-workspace.md](docs/nvim-workspace.md).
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

`hardtime.nvim` is disabled by default. `obsidian.nvim` (community fork `obsidian-nvim/obsidian.nvim`) is enabled for Markdown when `optional.obsidian = true` (the default); it auto-detects an existing vault (`OBSIDIAN_VAULT`, `~/Documents/Main`, `~/notes`) and disables its UI layer to keep the existing theme. Override in `lua/local.lua`:

```lua
return {
  optional = { hardtime = true, obsidian = false },
  workspace = {
    browser = { backend = "text" }, -- or "auto", "graphical", "external"
    pdf = { render_quality = 150, dark_mode = false },
  },
}
```

`presence.nvim` is enabled with `NVIM_DISCORD=1`. See [docs/nvim-workspace.md](docs/nvim-workspace.md) for workspace configuration, commands, keymaps, health checks, backup and rollback.
