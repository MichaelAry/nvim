# Complete shortcut reference

Main leader key: `Space`; local leader: `,`. Shortcuts are pressed sequentially: `Space f w` means `Space`, then `f`, then `w`. `Space` denotes the spacebar; `,` denotes `<localleader>` (used by Diffview and VimTeX).

Press `Space` and wait: which-key shows available commands. `Space ?` searches all keymaps; `Space f k` opens the keymap picker. Some commands appear only when an LSP server is attached, a tool is installed, or a specific buffer type is active; those conditions are noted in the tables.

## Contents

- [Core keys and editing](#core-keys-and-editing)
- [Windows, tabs and navigation](#windows-tabs-and-navigation)
- [Buffers](#buffers)
- [Search and navigation](#search-and-navigation)
- [Workspace and modes](#workspace-and-modes)
- [Study workspace: browser, PDF, documents, images](#study-workspace-browser-pdf-documents-images)
- [Bookmarks, cursors and yank history](#bookmarks-cursors-and-yank-history)
- [Git](#git)
- [Code and LSP](#code-and-lsp)
- [Diagnostics and lists](#diagnostics-and-lists)
- [Running and building](#running-and-building)
- [Projects](#projects)
- [HTTP, databases and preview](#http-databases-and-preview)
- [Debugging](#debugging)
- [Tests](#tests)
- [Terminal](#terminal)
- [Sessions](#sessions)
- [Plugins and maintenance](#plugins-and-maintenance)
- [Settings and toggles](#settings-and-toggles)
- [Text and objects](#text-and-objects)
- [Completion and snippets](#completion-and-snippets)
- [Plugin windows](#plugin-windows)
- [Availability conditions](#availability-conditions)

## Core keys and editing

| Mode | Keys | Action |
| --- | --- | --- |
| n, x | `j` / `k` | Move down / up by display line; with a count, move by logical line |
| n | `Space w` | Save file |
| n, i, x | `Ctrl-s` | Save changes (`:update`) |
| n | `Space q` | Close window with confirmation |
| n | `Space Q` | Quit Neovim with confirmation |
| n | `Ctrl-q` | Close window with unsaved-change confirmation |
| n | `Space n` | New empty file (`:enew`) |
| n | `Space R` | Rename current file |
| n | `Space /` | Toggle line comment (`gcc`) |
| x | `Space /` | Toggle selection comment (`gc`) |
| n | `gcc` | Toggle line comment |
| n | `gco` / `gcO` | Add comment below / above cursor |
| n | `Y` | Yank to end of line (`y$`) |
| n | `gx` | Open path or URL under cursor with system handler |
| x | `Space j` | Flash jump from selection |
| x | `Space f R` | Grug-far search/replace prefilled with selection |
| x | `Space l a` | Code actions for selection (when supported by LSP) |
| x | `Space l f` | Format selection (when server supports ranges) |
| x, s | `Tab` / `S-Tab` | Indent / unindent and keep selection |
| x | `<` / `>` | Unindent / indent and keep selection |
| n | `<C-BS>` | Clear multi-cursors (Neovim 0.13+) |
| n | `Space ?` | Search keymaps |
| n | `Space f k` | Keymap picker |
| n | `-` | Open current directory in Oil |
| n, x | `Alt-h` / `Alt-l` / `Alt-j` / `Alt-k` | Move line or selection left / right / down / up |
| n, x | `Alt-d` / `Alt-Shift-d` | Duplicate line or selection down / up |
| n, x | `Ctrl-a` / `Ctrl-x` | Increment / decrement value: number, hex, date, version, boolean, yes/no, on/off |

The Russian layout is mapped to physical QWERTY positions in normal mode; typing does not change the keyboard layout.

## Windows, tabs and navigation

| Mode | Keys | Action |
| --- | --- | --- |
| n | `\|` | Vertical split (`:vsplit`) |
| n | `\` | Horizontal split (`:split`) |
| n | `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l` | Move to left / lower / upper / right window |
| n | `Ctrl-Left` / `Ctrl-Right` | Shrink / grow window width |
| n | `Ctrl-Up` / `Ctrl-Down` | Shrink / grow window height |
| t | `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l` | Window navigation from terminal |
| n | `[t` / `]t` | Previous / next tab |
| n | `[b` / `]b` | Previous / next buffer |
| n | `<b` / `>b` | Move buffer tab left / right |
| n | `Space b \|` / `Space b \` | Open selected buffer in vertical / horizontal split |

## Buffers

| Keys | Action |
| --- | --- |
| `Space ,` | Open buffer picker |
| `Space b b` | Pick buffer by tabline label |
| `Space b d` | Close buffer by tabline label |
| `Space c` | Close current buffer |
| `Space C` | Force close current buffer without saving |
| `Space b p` | Previous buffer |
| `Space b c` | Close all buffers except current |
| `Space b C` | Close all buffers |
| `Space b l` | Close all buffers to the left |
| `Space b r` | Close all buffers to the right |
| `Space b s e` | Sort buffers by extension |
| `Space b s i` | Sort buffers by number |
| `Space b s m` | Sort buffers by modification |
| `Space b s p` | Sort buffers by full path |
| `Space b s r` | Sort buffers by relative path |
| `[b` / `]b` | Previous / next buffer |
| `<b` / `>b` | Move buffer left / right in tabline |

## Search and navigation

| Keys | Action |
| --- | --- |
| `Space Space` | Smart picker: recent and project files |
| `Space f s` | Smart picker: buffers, recent and files |
| `Space f f` | Project files (hidden files if `.git` exists) |
| `Space f F` | All files, including hidden and ignored |
| `Space f g` | Git files |
| `Space f o` | Recent files |
| `Space f O` | Recent files in current directory |
| `Space f a` | Neovim configuration files |
| `Space f b` | Buffers |
| `Space f B` | Grep open buffers |
| `Space f c` | Word under cursor |
| `Space f w` | Grep project (ripgrep) |
| `Space f W` | Grep everywhere including hidden/ignored files |
| `Space f l` | Lines in current file |
| `Space f '` | Marks |
| `Space f j` | Jump history |
| `Space f u` | Undo history |
| `Space f q` | Search quickfix |
| `Space f r` | Registers |
| `Space f m` | Man pages |
| `Space f h` | Neovim help |
| `Space f t` | Color schemes |
| `Space f T` | TODO/FIXME comments |
| `Space f p` | Projects |
| `Space f .` | Scratch buffers |
| `Space f <CR>` | Resume previous search |
| `Space f C` | Neovim commands |
| `Space f k` | Keymaps |
| `Space f n` | Notifications |
| `Space f R` | Grug-far project search and replace |
| `Space f R` (x) | Grug-far search and replace prefilled with selection |
| `Space j` | Flash jump |
| `Space J` | Flash Treesitter syntax selection |
| `Space l s` | Document symbols |
| `Space l S` | Symbols outline (Aerial) |
| `]y` / `[y` | Next / previous symbol (Aerial) |
| `]Y` / `[Y` | Next / previous symbol upward (Aerial) |
| `]r` / `[r` | Next / previous reference (Snacks words) |
| `]T` / `[T` | Next / previous TODO comment |

## Workspace and modes

| Keys | Action |
| --- | --- |
| `Space e` | Toggle Neo-tree explorer |
| `Space o` | Focus Neo-tree / return from it |
| `Space h` | Toggle dashboard |
| `Space z` or `Space u Z` | Toggle Zen |
| `Space Z` | Toggle Focus |
| `Space u z` | Maximize / restore window (Zoom) |
| `Space .` | Toggle scratch buffer for current project |
| `Space y p` | Copy full path of current file to system clipboard |
| `Space a a` | Align lines or selection by separator |
| `Space a A` | Align with preview |

## Study workspace: browser, PDF, documents, images

The `<Leader>s` prefix is dedicated to the integrated study workspace (existing mappings are not overwritten). Full Russian documentation: [docs/nvim-workspace.md](docs/nvim-workspace.md).

| Mode | Keys | Action |
| --- | --- | --- |
| n | `Space s` | Study and workspace command group (which-key) |
| n | `Space s b` | Browser: open URL or local file (default backend) |
| n | `Space s g` | Browser: embedded graphical browser (shoji) |
| n | `Space s t` | Browser: embedded text browser (w3m/lynx/elinks) |
| n | `Space s s` | Browser: search the web |
| n, x | `Space s u` | Browser: open URL under cursor / selection |
| n | `Space s v` | Browser: open in vertical split |
| n | `Space s h` | Browser: open in horizontal split |
| n | `Space s n` | Browser: open in new tab |
| n | `Space s l` | Browser: open localhost:3000 |
| n | `Space s e` | Browser: open in external browser |
| n | `Space s r` | Browser: reload page |
| n | `Space s [` | Browser: back |
| n | `Space s ]` | Browser: forward |
| n | `Space s x` | Browser: close |
| n | `Space s p o` | PDF: open |
| n | `Space s p v` | PDF: open in vertical split |
| n | `Space s p h` | PDF: open in horizontal split |
| n | `Space s p t` | PDF: open in new tab |
| n | `Space s p r` | PDF: recent documents |
| n | `Space s p b` | PDF: bookmarks |
| n | `Space s p c` | PDF: table of contents |
| n | `Space s p s` | PDF: search document |
| n | `Space s p d` | PDF: toggle dark mode |
| n | `Space s p e` | PDF: open externally |
| n | `Space s p q` | PDF: close viewer |
| n | `Space s d o` | Document: open |
| n | `Space s d p` | Document: preview read-only |
| n | `Space s d e` | Document: open externally |
| n, x | `Space s o` | Document: open link / attachment under cursor or selection |
| n | `Space s i o` | Image: open |
| n | `Space s i v` | Image: open in vertical split |
| n | `Space s i h` | Image: open in horizontal split |
| n | `Space s i t` | Image: open in new tab |
| n | `Space s i e` | Image: open externally |
| n | `Space s w s` | Workspace: study (notes + PDF) |
| n | `Space s w r` | Workspace: research (notes + browser) |
| n | `Space s w d` | Workspace: dev (source + browser + terminal) |
| n | `Space s w l` | Workspace: LaTeX (source + PDF) |

### Buffer-local viewer keys

| Buffer | Keys | Action |
| --- | --- | --- |
| PDF | `j` / `k` | Scroll down / up (native cursor movement in text mode) |
| PDF | `h` / `l` | Previous / next page |
| PDF | `n` / `p` | Next / previous page |
| PDF | `gg` / `G` | First / last page |
| PDF | `+` / `-` | Zoom in / out |
| PDF | `=` | Reset zoom (fit window) |
| PDF | `/` | Search the document text (Telescope picker) |
| PDF | `b` | Add bookmark with optional comment |
| PDF | `B` | Bookmarks picker |
| PDF | `t` | Table of contents picker |
| PDF | `d` | Toggle dark mode |
| PDF | `q` | Close PDF viewer |
| PDF | `z` / `e` | Upstream pdfreader zoom in / reset |
| Image | `+` / `-` / `=` | Zoom in / out / fit to window |
| Image | `q` | Close image viewer |
| Text browser | `q` | Close text browser |
| Text browser | `i`, `Enter` | Resume browser input |
| Text browser | `r` | Reload page |
| Text browser | `h` / `Left` | Back |
| Text browser | `l` / `Right` | Forward / follow link |
| Text browser | `/` | Search within page |
| Shoji page | `j` / `k`, `Ctrl-d` / `Ctrl-u`, `gg` / `G` | Scroll / page / top-bottom |
| Shoji page | `b` / `f` / `r` | Back / forward / reload |
| Shoji page | `o` / `i` / `q` | Address / force typing / close |
| Office preview | `q` / `e` | Close preview / open source externally |

## Bookmarks, cursors and yank history

| Keys | Action |
| --- | --- |
| `Space m a` | Pin current file in Harpoon |
| `Space m d` | Unpin current file |
| `Space m m` | Open pinned files menu |
| `Space 1` … `Space 5` | Jump to pinned file 1–5 (`Space 1`, `Space 2`, `Space 3`, `Space 4`, `Space 5`) |
| `Space m w` | Add cursors at matching words (Neovim 0.13+) |
| `Space m n` | Add cursors at search matches (Neovim 0.13+) |
| `Space m c` | Clear additional cursors |
| `Space m u` | Restore additional cursors |
| `Space y y` | Paste from recent yank history |
| `Space y c` | Clear yank history |

## Git

| Keys | Action |
| --- | --- |
| `Space g g` | Open LazyGit in a floating window |
| `Space g D` | Diffview: changes and conflicts |
| `Space g H` | Diffview: current file history |
| `Space g X` | Close Diffview |
| `Space g B` | Toggle inline line blame |
| `Space g a` | Line or selection history (`git log -L`) (normal/visual) |
| `Space g w` | Choose Git worktree |
| `Space g W` | Create Git worktree |
| `Space g v` | Compare current branch with another in Diffview |
| `Space g b` | Git branches |
| `Space g c` | Repository commits |
| `Space g C` | File commits |
| `Space g t` | Git status |
| `Space g T` | Git stash list |
| `Space g o` (n, x) | Open repository/file in browser |
| `Space g l` | Show line blame |
| `Space g L` | Full blame |
| `Space g p` | Preview Git hunk |
| `Space g r` | Reset Git hunk (normal and visual) |
| `Space g R` | Reset whole file |
| `Space g s` | Stage / unstage Git hunk (normal and visual) |
| `Space g S` | Stage file |
| `Space g d` | Compare file (`diffthis`) |
| `[g` / `]g` | Previous / next changed hunk |
| `[G` / `]G` | First / last changed hunk |
| `ig` (o, x) | Select Git hunk as a text object |

## Code and LSP

| Keys | Action |
| --- | --- |
| `Space l a` | Code actions |
| `Space l A` | Source actions |
| `Space l E` | Wrap with Emmet abbreviation (normal/visual) |
| `Space l b` | Open DevDocs for the current filetype |
| `Space l j` | Generate JSDoc/TSDoc annotation |
| `Space l m` | Search MDN for the word under the cursor |
| `Space l P` | Refresh npm dependency versions in `package.json` |
| `Space l f` | Format file (or selection in visual mode) |
| `Space l h` | Signature help |
| `Space l r` | Rename symbol |
| `Space l R` | Find references |
| `Space l G` | Workspace symbols |
| `Space l s` | Document symbols |
| `Space l S` | Symbols outline (Aerial) |
| `Space l l` | Refresh / enable CodeLens |
| `Space l L` | Run CodeLens |
| `Space l I` | none-ls information (`:NullLsInfo`) |
| `Space l i` | LSP health (`:checkhealth vim.lsp`) |
| `Space l o` | Organize imports via LSP (`source.organizeImports`) |
| `Space l p` | Choose Python environment and restart Pyright/Ruff |
| `Space l e` | Extract function (Refactoring.nvim, normal/visual) |
| `Space l v` | Extract variable (Refactoring.nvim, normal/visual) |
| `Space l n` | Inline variable (Refactoring.nvim, normal/visual) |
| `Space l d` | Diagnostic under cursor |
| `Space l D` | Search project diagnostics |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gI` | Go to implementation |
| `gy` | Type definition |
| `gK` | Signature help |
| `K` | Hover documentation |
| `gO` | Document symbols |
| `gra` / `grn` / `grr` | Code action / rename / references (native LSP) |
| `gri` / `grt` / `grx` | Implementation / type definition / CodeLens (native LSP) |
| `gl` | Diagnostic under cursor |
| `[d` / `]d` | Previous / next diagnostic in buffer |
| `[D` / `]D` | First / last diagnostic in buffer |
| `[e` / `]e` | Previous / next error |
| `[w` / `]w` | Previous / next warning |
| `Ctrl-W d` / `Ctrl-W Ctrl-D` | Show diagnostic under cursor |
| `Space u ?` | Automatic signature help (when supported) |
| `Space u f` / `Space u F` | Autoformat buffer / global |
| `Space u h` / `Space u H` | Inlay hints buffer / global |
| `Space u L` | CodeLens |
| `Space u Y` | LSP semantic highlighting in buffer |

## Diagnostics and lists

| Keys | Action |
| --- | --- |
| `Space x d` | Buffer diagnostics in picker |
| `Space x D` | Project diagnostics in picker |
| `Space x t` | Diagnostics in Trouble panel |
| `Space x q` | Open quickfix list |
| `Space x l` | Open location list |
| `Space l d` | Diagnostic under cursor |
| `Space l D` | Search project diagnostics |

## Running and building

| Keys | Action |
| --- | --- |
| `F8` or `Space r r` | Save and run current file |
| `Space r R` | Run file or project with arguments (prompts for arguments) |
| `Shift-F8` | Run current project |
| `Ctrl-F8` | Repeat last Overseer task |
| `Space r b` | Save and build file / check syntax or types |
| `Space r B` | Build current project |
| `Space r A` | Build CMake project with AddressSanitizer and UBSan |
| `Space r k` | Run Clippy for Cargo project |
| `Space r c` | Clean project build artifacts |
| `Space r s` | Stop running tasks |
| `Space r l` | Repeat last task |
| `Space r o` | Show last task output |
| `Space r e` | Choose `.env` file for tasks |
| `Space r i` | Choose standard input file |
| `Space r w` | Start web preview (project dev server, live-server or Python) |
| `Space r W` | Stop web preview |
| `Space r v` | Open the current preview URL in the browser |
| `Space r V` | Restart web preview |
| `Space r m` | Toggle Markdown preview in browser |
| `Space r p` | Choose project task in Overseer |
| `Space r t` | Open / close Overseer task list |
| `Space r a` | Overseer task actions |

## Projects

| Keys | Action |
| --- | --- |
| `Space P p` | Pick project |
| `Space P r` | Recent and favorite projects |
| `Space P a` | Add current project to favorites |
| `Space P d` | Remove current project from favorites |
| `Space P s` | Save project session |
| `Space P c` | Close project with confirmation |
| `Space P i` | Project information |
| `Space P t` | Open terminal in project root |

## HTTP, databases and preview

| Keys | Action |
| --- | --- |
| `Space H r` | Run HTTP request under cursor (Kulala) |
| `Space H a` | Run all requests in file |
| `Space H l` | Replay last request |
| `Space H e` | Open HTTP environment manager |
| `Space H o` | Toggle response headers |
| `Space D` | Open / close vim-dadbod-ui |
| `:MarkdownPreview` | Open Markdown preview in browser |
| `:MarkdownPreviewStop` | Close Markdown preview |
| `:WebPreview` | Start project or static web preview |
| `:WebPreviewStop` | Stop preview server |
| `:WebPreviewOpen` | Open the preview URL in the browser |
| `:WebPreviewRestart` | Restart preview server |
| `:DevdocsInstall` | Download offline DevDocs references |
| `:DevdocsOpen` | Open the DevDocs picker |
| `:DevdocsOpenCurrentFloat` | Open current filetype docs in a float |
| `:Neogen` | Generate JSDoc/TSDoc annotation |
| `:PackageInfoShowForce` | Refresh npm version hints |
| `:HighlightColors Toggle` | Toggle inline color previews |

## Debugging

| Keys | Action |
| --- | --- |
| `F5` or `Space d c` | Start / continue debugging |
| `F6` or `Space d p` | Pause |
| `F9` or `Space d b` | Toggle breakpoint |
| `Shift-F9` or `Space d C` | Conditional breakpoint |
| `Space d B` | Clear all breakpoints |
| `F10` or `Space d o` | Step over |
| `F11` or `Space d i` | Step into |
| `Shift-F11` or `Space d O` | Step out |
| `Ctrl-F5` or `Space d r` | Restart |
| `Space d s` | Run to cursor |
| `Shift-F5` or `Space d Q` | Terminate debug session |
| `Space d q` | Close debug session |
| `Space d R` | Toggle debugger REPL |
| `Space d E` | Evaluate expression (visual: selection) |
| `Space d h` | Show value under cursor |
| `Space d u` | Toggle debugger UI panels |

## Tests

| Keys | Action |
| --- | --- |
| `Space T n` | Run nearest test |
| `Space T f` | Run tests in current file |
| `Space T a` | Run all project tests |
| `Space T d` | Debug nearest test via DAP |
| `Space T w` | Toggle test watch |
| `Space T l` | Repeat last test run |
| `Space T c` | Show coverage (`CoverageToggle`) |
| `Space T s` | Toggle Neotest summary |
| `Space T o` | Open test output |
| `Space T x` | Stop tests |

## Terminal

| Keys | Action |
| --- | --- |
| `Space t f` | Floating terminal |
| `Space t h` | Horizontal terminal |
| `Space t v` | Vertical terminal (width 80) |
| `Space t l` | LazyGit (when installed) |
| `Space t n` | Node.js terminal (when `node` is available) |
| `Space t p` | Python terminal (when `python`/`python3` is available) |
| `Space t u` | `gdu` terminal (when installed) |
| `Space t t` | `btm` terminal (when installed) |
| `F7` | Toggle terminal (normal, terminal, insert) |
| `Ctrl-'` | Toggle terminal (normal, terminal, insert) |
| `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l` | Window navigation from terminal |

## Sessions

| Keys | Action |
| --- | --- |
| `Space S .` | Restore session for current directory |
| `Space S l` | Restore last session |
| `Space S s` | Save current session |
| `Space S S` | Save session for current directory |
| `Space S t` | Save session for current tab |
| `Space S f` | Choose and load a session |
| `Space S F` | Choose a directory session |
| `Space S d` | Delete a session |
| `Space S D` | Delete a directory session |

## Plugins and maintenance

| Keys | Action |
| --- | --- |
| `Space p i` | Install plugins |
| `Space p s` | Open Lazy status |
| `Space p S` | Sync plugins (`:Lazy sync`) |
| `Space p u` | Check for plugin updates |
| `Space p U` | Update plugins |
| `Space p a` | Update Lazy and Mason |
| `Space p m` | Open Mason |
| `Space p M` | Update Mason tools |
| `Space p p` | Plugin startup profile |
| `Space p B` | Create configuration archive (`:ConfigBackup`) |

## Settings and toggles

| Keys | Action |
| --- | --- |
| `Space u a` | Autopairs |
| `Space u A` | Rooter autochdir |
| `Space u b` | Toggle dark / light background |
| `Space u c` | Completion in current buffer |
| `Space u C` | Completion globally |
| `Space u d` | Diagnostics |
| `Space u D` | Dismiss notifications |
| `Space u f` | Autoformat current buffer |
| `Space u F` | Autoformat globally |
| `Space u g` | Sign column |
| `Space u >` | Fold column |
| `Space u h` | Inlay hints in buffer |
| `Space u H` | Inlay hints globally |
| `Space u i` | Indent settings |
| `Space u l` | Statusline |
| `Space u L` | CodeLens |
| `Space u M` | Inline color highlighting (HEX/RGB/HSL/Tailwind) |
| `Space u n` | Line numbering |
| `Space u N` | Notifications |
| `Space u p` | Paste mode |
| `Space u r` | Reference highlighting (Snacks words) |
| `Space u s` | Spellcheck |
| `Space u S` | Conceal |
| `Space u t` | Tabline |
| `Space u T` | Treesitter code context |
| `Space u u` | URL highlighting |
| `Space u v` | Diagnostic virtual text |
| `Space u V` | Diagnostic virtual lines |
| `Space u w` | Line wrap |
| `Space u y` | Buffer syntax highlighting |
| `Space u Y` | LSP semantic highlighting in buffer |
| `Space u z` | Maximize window (Zoom) |
| `Space u Z` | Zen |
| `Space u ?` | Automatic signature help |
| `Space u \|` | Indent guides |

## Text and objects

### Comments and Flash

| Keys | Action |
| --- | --- |
| `gcc` | Toggle line comment |
| `gc` + motion or selection | Toggle comment over range |
| `gc` (o) | Comment text object |
| `gco` / `gcO` | Add comment below / above |
| `Space /` | Comment line (n) or selection (x) |
| `Space j` | Flash jump (n, x) |
| `Space J` | Flash Treesitter selection (n) |

### Tree-sitter text objects

Select (`o`, `x`):

| Keys | Object |
| --- | --- |
| `ak` / `ik` | Block: outer / inner |
| `ac` / `ic` | Class: outer / inner (when language provides query) |
| `a?` / `i?` | Conditional: outer / inner |
| `af` / `if` | Function: outer / inner |
| `ao` / `io` | Loop: outer / inner |
| `aa` / `ia` | Argument: outer / inner |
| `ig` | Git hunk (Gitsigns) |
| `an` / `in` | Treesitter parent / child node |
| `[n` / `]n` | Previous / next Treesitter node |
| `[N` / `]N` | Previous / next sibling node |

Move (`n`, `x`, `o`):

| Keys | Action |
| --- | --- |
| `[k` / `]k` | Previous / next block start |
| `[K` / `]K` | Previous / next block end |
| `[f` / `]f` | Previous / next function start |
| `[F` / `]F` | Previous / next function end |
| `[a` / `]a` | Previous / next argument start |
| `[A` / `]A` | Previous / next argument end |

Swap (`n`, `x`, `o`):

| Keys | Action |
| --- | --- |
| `<K` / `>K` | Swap block with previous / next |
| `<F` / `>F` | Swap function with previous / next |
| `<A` / `>A` | Swap argument with previous / next |

### Surround, align, split

| Mode | Keys | Action |
| --- | --- | --- |
| n | `gsa` | Add surrounding (e.g. `gsaiw"`) |
| n | `gsd` | Delete surrounding |
| n | `gsr` | Replace surrounding |
| n, o | `gsf` / `gsF` | Find surrounding right / left |
| n | `gsh` | Highlight surrounding |
| x | `gsa` | Add surrounding to selection |
| n, x | `gS` | Split arguments onto lines or join them |
| n, x | `Space a a` | Align by separator |
| n, x | `Space a A` | Align with preview |
| i | `Alt-e` | Fast wrap via nvim-autopairs |

### Move, duplicate, case and values

| Mode | Keys | Action |
| --- | --- | --- |
| n, x | `Alt-h` / `Alt-l` / `Alt-j` / `Alt-k` | Move line or selection left / right / down / up |
| n, x | `Alt-d` / `Alt-Shift-d` | Duplicate line or selection down / up |
| n, x | `Ctrl-a` / `Ctrl-x` | Increment / decrement number, hex, date, version, boolean, yes/no, on/off |
| n | `Space v c` | Convert word to `camelCase` |
| n | `Space v p` | Convert word to `PascalCase` |
| n | `Space v s` | Convert word to `snake_case` |
| n | `Space v k` | Convert word to `kebab-case` |
| n | `Space v u` | Convert word to `UPPER_CASE` |
| n | `Space v l` | Convert word to `lowercase` |
| n | `Space v t` | Convert word to `Title Case` |
| x | `Space v c/p/s/k/u/l/t` | Convert selection to selected case |
| n | `-` | Open current directory in Oil |

## Completion and snippets

Completion preselects the first item, previews ghost text, opens documentation after 60 ms (up to 112×30) and shows signature help on `(` while preserving normal `Enter` behavior. In JavaScript, TypeScript, JSX and TSX the LSP completion list includes JSDoc and auto-import entries.

### Web snippets

Available in `javascript`, `typescript`, `javascriptreact` and `typescriptreact`. React snippets are additionally available for JSX/TSX. Use `Tab` / `Shift-Tab` to move between snippet fields.

| Trigger | Result |
| --- | --- |
| `clg` | `console.log(...)` |
| `cer` | `console.error(...)` |
| `ctb` | `console.table(...)` |
| `ael` | `addEventListener` with handler body |
| `afn` | Arrow function with body |
| `asfn` | Async arrow function with body |
| `fetch` | `fetch` with `response.ok` check and JSON parse |
| `express` | Minimal Express GET server |
| `ust` | `useState` hook (typed in TS/TSX) |
| `uef` | `useEffect` hook with dependency array |
| `urf` | `useRef` hook |
| `tc` | `try/catch` block (TypeScript/TSX and JavaScript) |

friendly-snippets additionally provides `qs`, `qsa`, `ae`, `rfc`, `rfce`, JSX wrappers and many standard language snippets.

### Insert mode

| Keys | Action |
| --- | --- |
| `Ctrl-Space` | Show completion or toggle documentation |
| `Tab` | Next item / next snippet field / show list |
| `Shift-Tab` | Previous item / previous snippet field |
| `Ctrl-n` / `Ctrl-p` | Next / previous item (with list shown) |
| `Ctrl-j` / `Ctrl-k` | Next / previous item with fallback |
| `Up` / `Down` | Previous / next item with fallback |
| `Enter` | Accept selected item or insert newline |
| `Ctrl-y` | Accept selected item or first suggestion |
| `Ctrl-e` | Cancel completion |
| `Ctrl-u` / `Ctrl-d` | Scroll documentation up / down |

### Command-line

| Keys | Action |
| --- | --- |
| `Ctrl-Space` | Show command completion |
| `Tab` / `Shift-Tab` | Show list / next or previous item |
| `Ctrl-n` / `Ctrl-p` | Next / previous item |
| `Left` / `Right` | Previous / next item |
| `Ctrl-y` | Accept selected item |
| `Ctrl-e` | Cancel completion |
| `End` | Hide completion menu |

## Plugin windows

### Neo-tree

| Keys | Action |
| --- | --- |
| `Space` | Expand / collapse node |
| `Enter`, `l`, double-click | Open file / descend to child node |
| `h` | Go to parent or collapse node |
| `C` | Collapse node |
| `z` | Collapse all nodes |
| `P` | Toggle floating preview |
| `Ctrl-p` | Focus preview window |
| `Ctrl-b` / `Ctrl-f` | Scroll preview up / down |
| `O` or `Shift-Enter` | Open with system application |
| `Y` | Copy path / name / URI menu |
| `a` / `A` | Create file / directory |
| `d` / `r` / `b` | Delete / rename / rename basename |
| `m` | Move |
| `y` / `x` / `c` / `p` | Copy / cut / copy path / paste |
| `u` | Undo action |
| `U` | Restore from trash |
| `s` / `S` / `t` | Open in vertical / horizontal split / new tab |
| `w` | Open via window picker |
| `e` | Toggle auto-expand width |
| `i` | Show file details |
| `H` | Toggle hidden files |
| `.` | Set current directory as root |
| `/` | Fuzzy finder |
| `#` | Fuzzy sorter |
| `D` | Fuzzy directory finder |
| `R` | Refresh list |
| `<Esc>` | Cancel / close |
| `q` | Close Neo-tree window |
| `?`, `T`, `f`, `o` | Show Neo-tree help |
| `Tab` | Select multiple items |
| `Ctrl-;` | Clear selection |
| `Ctrl-S-I` | Invert selection |
| `Ctrl-R` | Clear clipboard |
| `Ctrl-X` | Clear filter |
| `Ctrl-S` | Quick jump |
| `[b` / `]b` | Previous / next source |
| `]g` / `[g` | Next / previous modified Git file |
| `f /` | Apply filter |
| `f f` / `f F` | Find files / all files in directory |
| `f w` / `f W` | Find words / all words in directory |
| `Ctrl-j` / `Ctrl-k` | Fuzzy finder: down / up |
| `o c` / `o d` / `o g` / `o m` | Sort by created / diagnostics / Git status / modified |
| `o n` / `o s` / `o t` | Sort by name / size / type |
| `T f` / `T h` / `T v` | Open terminal in file directory: floating / horizontal / vertical |
| `d` (x), `x` (x), `y` (x), `U` (x) | Delete / cut / copy / restore selected items |

### Diffview

All standard Diffview `<leader>` bindings are remapped to `<localleader>` (`,`) to avoid conflicts with global `Space b` and `Space e`.

| Mode | Keys | Action |
| --- | --- | --- |
| diff | `Tab` / `Shift-Tab` | Next / previous file |
| diff | `[F` / `]F` | First / last file |
| diff | `gf` | Open file in previous tabpage |
| diff | `Ctrl-w Ctrl-f` | Open file in a new split |
| diff | `Ctrl-w gf` | Open file in a new tabpage |
| diff | `,e` | Focus file panel |
| diff | `,b` | Toggle file panel |
| diff | `g Ctrl-x` | Cycle Diffview layout |
| diff | `[x` / `]x` | Previous / next conflict |
| diff | `,co` / `,ct` / `,cb` / `,ca` | Choose ours / theirs / base / all conflict version |
| diff | `dx` | Delete conflict region |
| diff | `,cO` / `,cT` / `,cB` / `,cA` | Choose version for entire file |
| diff | `dX` | Delete conflict region in entire file |
| diff | `g?` | Diffview help |
| diff3 | `2do` / `3do` | Take hunk from ours / theirs |
| diff4 | `1do` / `2do` / `3do` | Take hunk from base / ours / theirs |
| file panel | `j` / `Down`, `k` / `Up` | Next / previous entry |
| file panel | `Enter`, `o`, `l`, double-click | Open selected entry |
| file panel | `-`, `s` | Stage / unstage selected entry |
| file panel | `S` / `U` | Stage all / unstage all |
| file panel | `X` | Restore entry to left-side state |
| file panel | `L` | Open commit log |
| file panel | `zo` / `zc` / `za` / `zR` / `zM` | Open / close / toggle / open all / close all folds |
| file panel | `Ctrl-b` / `Ctrl-f` | Scroll list up / down |
| file panel | `i` / `f` / `R` | List or tree view / flatten directories / refresh |
| file panel | `g?` | File panel help |
| file history | `g!` | Options panel |
| file history | `Ctrl-A-d` | Open entry under cursor in Diffview |
| file history | `y` | Copy commit hash |
| file history | `L` / `X` | Commit details / restore file to selected commit |
| option panel | `Tab` / `q` / `g?` | Change option / close / help |
| help panel | `q` / `Esc` | Close help |

### Which-key, dashboard and pickers

| Window | Keys | Action |
| --- | --- | --- |
| Which-key | `Esc` | Close popup |
| Which-key | `Backspace` | Go back one level |
| Which-key | `Ctrl-d` / `Ctrl-u` | Scroll popup down / up |
| Dashboard | `n` | New file |
| Dashboard | `f` | Find file |
| Dashboard | `o` | Recent files |
| Dashboard | `w` | Search word |
| Dashboard | `'` | Marks |
| Dashboard | `s` | Last session |
| Dashboard | `p` | Projects |
| Dashboard | `g` | LazyGit |
| Dashboard | `c` | Configuration health |
| Dashboard | `q` | Quit |
| Picker | `Space ?` | Outside picker: search keymaps with descriptions |

Snacks Picker and other plugins also provide their own window-local mappings; use `Space ?`, `Space f k`, `:map`, `:map!` or `:tmap` to inspect active mappings.

## Availability conditions

- **Neovim 0.13+**: `Space m w`, `Space m n`, `Space m c`, `Space m u`, `Ctrl-BS` (native multi-cursor). On older versions these mappings are not created.
- **LSP server**: `Space l a`, `Space l A`, `Space l f`, `Space l h`, `Space l r`, `Space l R`, `Space l G`, `Space l l`, `Space l L`, `Space u ?`, `Space u f/F`, `Space u h/H`, `Space u L`, `Space u Y` and direct LSP keys (`gd`, `gD`, `gy`, `gK`, `K`, `gO`, etc.) appear only when the server supports the method.
- **LSP CodeLens**: `Space l l`, `Space l L`, `Space u L` require CodeLens support.
- **Inlay hints / semantics**: `Space u h`, `Space u H`, `Space u Y` require the corresponding server capabilities.
- **none-ls**: `Space l I` is available when none-ls is loaded and `:NullLsInfo` exists.
- **ripgrep**: `Space f w`, `Space f W`, and `f w` / `f W` in Neo-tree.
- **Git + LazyGit**: `Space g g` and `Space t l` appear when both executables exist. Gitsigns keys (`Space g l/L/p/r/R/s/S/d`, `[g/]g`, `ig`) work in Git repository files after Gitsigns attaches.
- **Terminal**: `Space t n`, `Space t p`, `Space t u`, `Space t t` require `node`, `python`/`python3`, `gdu` or `btm` respectively.
- **Tree-sitter text objects**: `ac`/`ic` and other objects are created per buffer only when the language query contains the capture. Movement and swap keys (`]k`, `]f`, `>K`, etc.) need a Treesitter parser.
- **Aerial**: `]y`, `[y`, `]Y`, `[Y` work in buffers where Aerial is available; `Space l S` toggles the outline panel.
- **Explorer/Oil**: Neo-tree keys work in the Neo-tree window; `-` opens Oil from any normal buffer.
- **Diffview**: bindings work inside Diffview; exit with `Space g X` or the `,`-based keys in the table above.
- **Profiles**: Mason tool sets and feature availability depend on `minimal`, `web`, `systems`, `backend`, `full`; HTTP keys require `features.http`, database keys require `features.database`, LaTeX requires `features.latex`.
- **Web extensions**: Tailwind and Emmet LSPs attach to their supported web filetypes and require the corresponding Mason tools (included in the `web` and `full` profiles). `Space l b` needs docs downloaded with `:DevdocsInstall`; `Space l P` is useful in `package.json` buffers; `Space l E` works where `emmet-language-server` is attached; `Space u M` toggles color previews.
- **Web preview**: `Space r w` prefers a `package.json` `dev`/`start`/`serve` script, then `live-server`, then Python's HTTP server; `Space r W` / `Space r v` / `Space r V` control the active preview. Stop a running preview before switching projects.
- **Python environment**: `Space l p` saves the selected interpreter for the project root and restarts Pyright/Ruff.
- **Project actions**: `Space r B`, `r c`, `r k`, `r A`, `r R`, `Shift-F8` depend on detected project and available command/marker. Single-file execution uses `F8`/`Space r r` and `Space r b`.
- **Terminal function keys**: `Shift-F5`, `Ctrl-F5`, `Shift-F9`, `Shift-F11` may arrive as `F17`, `F29`, `F21`, `F23` in some terminals; AstroNvim maps both forms automatically.
- **Browser**: `Space s g` / graphical mode require kitty or Ghostty, `nvim_ui_send`, the `shoji` lazy plugin and Docker image `shoji:0.4.0`; otherwise graphical mode falls back to the text browser with a notification. `Space s t` needs `w3m`, `lynx` or `elinks`. `Space s l` opens `http://127.0.0.1:3000/` (`:BrowserLocalhost [port]` accepts another port). `Space s u` and `Space s o` work when a URL/link is under the cursor or selected.
- **PDF**: `Space s p ...` documentation and rendering need `pdftoppm`, `pdftotext`, `pdfinfo`, `pdftohtml`, ImageMagick `magick` (dark mode) and the `pdfreader.nvim` lazy plugin; unsupported terminals automatically use text mode. Buffer-local PDF keys exist only in `*.pdf` buffers.
- **Documents**: `Space s d o` / `Space s d p` / `Space s o` use native Neovim for Markdown/text/HTML, the PDF/image viewers where applicable, and `pandoc` for DOCX/ODT/RTF/EPUB read-only previews. `Space s o` resolves Markdown links, wiki links and Obsidian attachments.
- **Images**: image buffers require a supported terminal (kitty/ghostty) for graphical display; SVG/TIFF/AVIF need ImageMagick. Remote Markdown images are blocked unless `workspace.images.allow_remote = true`.
- **Workspaces**: `Space s w ...` and `:StudyWorkspace`, `:ResearchWorkspace`, `:DevWorkspace`, `:LatexWorkspace` require the relevant files/pickers; cancellation creates no tab. `LatexWorkspace` works with VimTeX/TeX Live; PDF refresh needs a successful compilation.
- **Obsidian**: `obsidian.nvim` loads on Markdown buffers when `optional.obsidian = true`; the existing vault is auto-detected (`OBSIDIAN_VAULT`, `~/Documents/Main`, `~/notes`).
- **Documentation checks**: `scripts/check-keymaps.lua` verifies coverage of global leader mappings in this file; `scripts/generate-keymaps.lua` writes `KEYMAPS.generated.md`.
