# Neovim · AstroNvim 6

Персональная конфигурация Neovim на базе [AstroNvim 6](https://github.com/AstroNvim/AstroNvim) и [lazy.nvim](https://github.com/folke/lazy.nvim). Тёмная монохромная палитра, русская раскладка в нормальном режиме, LSP, форматирование при сохранении, отладка, тесты, сборка проектов, HTTP-клиент, работа с базами данных и собственные инструменты рабочего пространства.

- Репозиторий: <https://github.com/MichaelAry/nvim>
- Полный справочник сочетаний клавиш: [KEYMAPS.md](KEYMAPS.md)
- Основная клавиша-лидер: `Space`, локальная — `,`

## Возможности

- **Рабочее пространство**: Focus, Zen и Zoom, проводник Neo-tree справа, Oil для файловой системы как текста, стартовый экран с проектами и недавними файлами, сессии каталога.
- **Поиск и навигация**: Snacks Picker, Flash, Harpoon, Aerial, Trouble, Treesitter-контекст, Grug-far, история копирований, плавная прокрутка.
- **Редактирование**: mini.move, mini.ai, mini.surround, mini.align, mini.splitjoin, dial.nvim, text-case.nvim, автоформатирование, мультикурсоры Neovim 0.13+.
- **Разработка**: LSP через AstroLSP, дополнение Blink, отладка DAP, запуск и сборка файлов и проектов через Overseer, тесты Neotest, покрытие кода.
- **Проекты**: автоопределение Cargo, Go, CMake, Make, Maven, Gradle, .NET, Node.js (npm/pnpm/Yarn/Bun), Python; выбор окружения, аргументов и стандартного ввода; задачи, повтор и остановка процессов.
- **Языки**: Bash, HTML/CSS, JavaScript/TypeScript/JSX/TSX, C/C++, C#, Python, Java, Rust, Go, Lua, Dockerfile, YAML/Compose, JSON/JSONC, TOML, Markdown, SQL, LaTeX.
- **Дополнительно**: HTTP-клиент Kulala, базы данных vim-dadbod-ui, предпросмотр Markdown и веб-страниц, VimTeX, рефакторинг Refactoring.nvim, необязательные hardtime и Obsidian.
- **Git**: LazyGit, Gitsigns с переключаемым blame, Diffview, история строки/выделения, управление worktree.
- **Оформление**: монохромная тема `astrodark`, русские подписи which-key, адаптивная строка состояния, ASCII-режим без Nerd Font.

## Требования

- **Neovim 0.12+**. AstroNvim 6 поддерживает 0.11+, но закреплённая ветка `nvim-treesitter` требует 0.12. Мультикурсоры доступны в Neovim 0.13+.
- **Git**, компилятор C, `tar`, `curl`, `ripgrep` — для установки плагинов, Treesitter и поиска.
- **Node.js с npm**, **Python**, **Go**, **Rust** (с `rustfmt` и `rust-src`), **JDK**, **.NET SDK** — для соответствующих языков и инструментов.
- **Nerd Font** желателен. Без него запускайте `NVIM_ASCII=1 nvim`.
- **Firefox** — для отладки веб-страниц; **pdflatex** — для LaTeX.

Плагины и инструменты устанавливаются через lazy.nvim и Mason. Тяжёлые SDK лежат вне репозитория, в `~/.local/share/nvim/sdk`, и подключаются [lua/core/toolchains.lua](lua/core/toolchains.lua).

## Установка

### Скрипт установки

```bash
git clone https://github.com/MichaelAry/nvim.git ~/.config/nvim
cd ~/.config/nvim
scripts/install.sh --profile full
```

Скрипт проверяет версии Neovim и системные зависимости, архивирует существующую конфигурацию, копирует файлы и при подтверждении выполняет `:Lazy restore` и `:MasonToolsInstallSync`. Системные пакеты автоматически не устанавливаются. Полезные флаги: `--dry-run`, `--yes`, `--skip-mason`, `--target DIR`.

### Вручную

```bash
git clone https://github.com/MichaelAry/nvim.git ~/.config/nvim
nvim
```

При первом запуске lazy.nvim установится и подтянет плагины. Затем в Neovim:

```vim
:Lazy restore
:MasonToolsInstall
:checkhealth
:checkhealth vim.lsp
:ConfigHealth
```

### Локальные SDK

Эти каталоги не входят в Git и переносятся отдельно:

| Путь в `~/.local/share/nvim/sdk` | Назначение |
| --- | --- |
| `bin/` | LazyGit, cargo-nextest и другие локальные бинарники |
| `node/node_modules/.bin/` | `tsx`, TypeScript |
| `jdk/` | JDK для Java и JDT LS |
| `dotnet/` | .NET SDK для C# и отладки |
| `jdtls/` | Локальная сборка Eclipse JDT LS |
| `latexindent/lib/` | Совместимая `libcrypt` для Fedora |

## Профили и локальные настройки

Профиль задаётся переменной `NVIM_PROFILE` или в локальном файле `lua/local.lua` (исключён из Git; пример — [lua/local.lua.example](lua/local.lua.example)).

| Профиль | Набор инструментов Mason |
| --- | --- |
| `minimal` | Lua, Bash, JSON/YAML/TOML, Treesitter |
| `web` | `minimal` + HTML/CSS/JS/TS, ESLint, Biome, Prettier, Firefox/JS DAP |
| `systems` | `minimal` + C/C++, Rust, Go, Clang/CodeLLDB/Delve, cargo-nextest |
| `backend` | `minimal` + Python, Java, C#, Go, SQL, Docker, соответствующие DAP |
| `full` | всё перечисленное + Markdown и LaTeX |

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

## Структура репозитория

| Путь | Назначение |
| --- | --- |
| [init.lua](init.lua) | Точка входа: lazy.nvim, `core.toolchains`, `lazy_setup`, `polish` |
| [lua/config.lua](lua/config.lua) | Загрузка профиля и пользовательских настроек |
| [lua/core/profiles.lua](lua/core/profiles.lua) | Профили, группы инструментов и значения по умолчанию |
| [lua/core/toolchains.lua](lua/core/toolchains.lua) | Подключение локальных SDK |
| [lua/core/health.lua](lua/core/health.lua) | Команды `:ConfigHealth` и `:ConfigInfo` |
| [lua/languages/](lua/languages/) | Настройки LSP и парсеров по языкам |
| [lua/ui/palette.lua](lua/ui/palette.lua) | Монохромная палитра и цвета терминала |
| [lua/plugins/](lua/plugins/) | Спецификации плагинов и групп клавиш |
| [lua/plugins/editor.lua](lua/plugins/editor.lua) | mini.move, dial, text-case, mini.ai, Oil, rainbow-delimiters, render-markdown, Trouble, refactoring |
| [lua/plugins/tools.lua](lua/plugins/tools.lua) | Kulala, vim-dadbod, VimTeX, Markdown Preview, покрытие |
| [lua/plugins/shortcuts.lua](lua/plugins/shortcuts.lua) | Пользовательские сочетания клавиш |
| [lua/plugins/interface.lua](lua/plugins/interface.lua) | Стартовый экран, строка состояния, Neo-tree, уведомления |
| [lua/plugins/astrocore.lua](lua/plugins/astrocore.lua) | Опции, диагностика, автокоманды и общие клавиши |
| [lua/plugins/astrolsp.lua](lua/plugins/astrolsp.lua) | Сборка LSP-конфигурации из языковых модулей и форматирование |
| [lua/plugins/astroui.lua](lua/plugins/astroui.lua) | Тема и подсветка, включая rainbow-delimiters, render-markdown, Trouble |
| [lua/workbench/run.lua](lua/workbench/run.lua) | Запуск текущего файла, аргументы, окружение, stdin, задачи Overseer |
| [lua/workbench/build.lua](lua/workbench/build.lua) | Определение проекта и действия run/build/check/test/clean/clippy/asan |
| [lua/workbench/projects.lua](lua/workbench/projects.lua) | Избранные и недавние проекты, сессии, информация, терминал |
| [lua/workbench/backup.lua](lua/workbench/backup.lua) | Резервные копии конфигурации и восстановление |
| [lua/workbench/edit.lua](lua/workbench/edit.lua) | Дублирование строк, dial, преобразование регистра |
| [lua/workbench/python.lua](lua/workbench/python.lua) | Поиск и выбор Python-окружения, перезапуск LSP |
| [lua/workbench/git.lua](lua/workbench/git.lua) | Worktree, сравнение с веткой, история строки |
| [lua/workbench/web.lua](lua/workbench/web.lua) | Предпросмотр статических сайтов |
| [lua/workbench/mode.lua](lua/workbench/mode.lua) | Focus, Zen и Zoom |
| [lua/workbench/session.lua](lua/workbench/session.lua) | Восстановление сессий |
| [lua/workbench/history.lua](lua/workbench/history.lua) | История недавних `y` |
| [lua/workbench/labels.lua](lua/workbench/labels.lua) | Русские подписи which-key |
| [scripts/install.sh](scripts/install.sh) | Установка на машину |
| [scripts/generate-keymaps.lua](scripts/generate-keymaps.lua) | Генерация `KEYMAPS.generated.md` из активной сессии |
| [scripts/check-keymaps.lua](scripts/check-keymaps.lua) | Проверка, что все глобальные лидер-сочетания описаны в `KEYMAPS.md` |
| [KEYMAPS.md](KEYMAPS.md) | Полный справочник сочетаний клавиш |
| `.gitignore` | Исключает `lua/local.lua`, секреты, резервные копии и служебные заметки агентов |

## Как устроена конфигурация

### Запуск

1. `init.lua` проверяет lazy.nvim.
2. `core/toolchains.lua` добавляет локальные SDK в окружение Neovim.
3. `core/profiles.lua` собирает настройки профиля и `lua/local.lua`.
4. `lazy_setup.lua` подключает AstroNvim 6, community и локальные плагины.
5. `polish.lua` настраивает filetype-правила, раскладку, автокоманды, резервное копирование и команды.

### Раскладка и лидер

- `Space` — основная клавиша-лидер; нажмите и подождите, чтобы увидеть which-key с русскими подписями.
- `,` — локальная клавиша-лидер; используется в Diffview и VimTeX.
- `Space ?` — поиск по сочетаниям, `Space f k` — список клавиш в picker.
- В нормальном режиме русские буквы соответствуют физическим клавишам QWERTY; раскладка при вводе сохраняется.

### Focus, Zen и Zoom

- `Space Z` — **Focus**: центрирует текст до 104 символов, включает перенос, скрывает номера, знаки и направляющие.
- `Space z` или `Space u Z` — **Zen**: дополнительно отключает диагностику, дополнение, автоматические сигнатуры, inlay hints, CodeLens и контекст.
- `Space u z` — **Zoom**: разворачивает окно без потери оформления.
- Повторите сочетание или выполните `:close`. Автоформатирование в Zen продолжает работать.

### Редактирование

- `mini.move` — `Alt-h/j/k/l` для перемещения строк и выделений; `Alt-d` / `Alt-Shift-d` дублируют строку или выделение вниз/вверх.
- `dial.nvim` — `Ctrl-a` / `Ctrl-x` увеличивают и уменьшают числа, hex, даты, версии, `true/false`, `yes/no`, `on/off`.
- `text-case.nvim` — `Space v c/p/s/k/u/l/t` преобразуют слово или выделение в camelCase, PascalCase, snake_case, kebab-case, UPPER_CASE, lowercase, Title Case.
- `mini.ai` расширяет текстовые объекты; `mini.surround` — обрамления `gsa/gsd/gsr`; `mini.align` — `Space a a/aA`; `mini.splitjoin` — `gS`.
- `Space /` комментирует строку/выделение. `Space y y` вставляет из истории копирований.
- `-` открывает текущий каталог в Oil.
- `render-markdown.nvim` включается для Markdown; `:MarkdownPreview` открывает предпросмотр в браузере (`Space r m` — переключить).

### LSP и форматирование

- Серверы подключаются через AstroLSP; настройки каждого языка лежат в `lua/languages/`.
- Автоформатирование при сохранении отключается для больших файлов: порог — **1 МиБ**, **30 000 строк**, длинные строки. Таймаут — 2500 мс.
- Встроенное форматирование отключено у серверов, дублирующих внешние форматтеры: `lua_ls`, `bashls`, `ts_ls`, `html`, `cssls`, `jsonls`, `yamlls`, `docker_compose_language_service`, `pyright`, `biome`.
- Форматирование: StyLua, shfmt, Prettier, Ruff, clangd + clang-format, rustfmt, gofumpt, Taplo, latexindent.
- `Space l f` форматирует файл или выделение; `Space l o` организует импорты; `Space l p` выбирает Python-окружение и перезапускает `pyright`/`ruff`.
- `Space l e`, `Space l v`, `Space l n` — извлечение функции, извлечение переменной и встраивание переменной (Refactoring.nvim).

### Запуск, сборка и проекты

- `F8` или `Space r r` сохраняет и запускает текущий файл; `Space r R` — с аргументами.
- `Shift-F8` запускает текущий проект; `Space r B` собирает, `Space r b` собирает/проверяет файл, `Space r c` очищает, `Space r k` запускает Clippy, `Space r A` собирает CMake с ASan/UBSan.
- `Ctrl-F8` или `Space r l` повторяют последнюю задачу Overseer; `Space r s` останавливает запущенные процессы; `Space r o` открывает последний вывод.
- `Space r e` выбирает `.env`-файл для задачи, `Space r i` — файл стандартного ввода.
- `Space r p`, `Space r t`, `Space r a` — выбор, список и действия задач Overseer.
- `Space r w` запускает предпросмотр статического сайта через `live-server` (или `python3 -m http.server`), `Space r m` — предпросмотр Markdown.
- Проекты: `Space P p` выбор, `Space P r` недавние/избранные, `Space P a`/`Space P d` избранное, `Space P s` сохранить сессию, `Space P c` закрыть, `Space P i` информация, `Space P t` терминал проекта.
- Определение проекта: `.csproj/.sln/.slnx`, `Cargo.toml`, `go.mod`, `pom.xml`, `build.gradle*`, `CMakeLists.txt`, `Makefile`, `package.json`, `pyproject.toml`/`requirements.txt`/`manage.py`.
- Python-окружение ищется в `.venv`, `venv`, затем в `VIRTUAL_ENV`/`CONDA_PREFIX`; выбор можно сохранить для проекта.
- Для C/C++ доступны C17/C++20 с отладочными символами; CodeLLDB проверяет актуальность собранного файла и предлагает пересобрать устаревший бинарник.
- Для C# выбирайте проект внутри решения; Rust использует Cargo и при наличии `cargo-nextest` запускает `cargo nextest run`.

### Отладка и тесты

- `F5` / `F9` / `F10` / `F11` и `Space d ...` — управление DAP; `Space d E` вычисляет выражение или выделение.
- Адаптеры: CodeLLDB, Python debugpy, Delve, netcoredbg, js-debug-adapter, bash-debug-adapter, Firefox debug adapter, Java debug adapter.
- Neotest: `Space T n` ближайший тест, `Space T f` файл, `Space T a` все тесты, `Space T d` отладка теста, `Space T w` наблюдение, `Space T l` повтор, `Space T s` сводка, `Space T o` вывод, `Space T x` остановка, `Space T c` покрытие.
- Адаптеры: Python, Go, Rust, .NET, Vitest, Jest. Для покрытия используется `nvim-coverage` (если тестовая среда создаёт данные покрытия).

### Git и сервисы

- `Space g g` — LazyGit. `Space g B` переключает blame текущей строки, `Space g a` показывает историю строки/выделения, `Space g w`/`Space g W` работают с worktree, `Space g v` сравнивает с веткой.
- `Space g D` / `Space g H` / `Space g X` — Diffview.
- `Space H r/a/l/e/o` — Kulala: выполнить запрос под курсором, все запросы, повторить, окружение, заголовки ответа.
- `Space D` — vim-dadbod-ui; клиенты `sqlite3`, `psql`, `mysql` проверяются в `:ConfigHealth`.
- `Space x t` — Trouble с диагностикой; `Space x d` / `Space x D` — picker диагностики файла/проекта.

### Интерфейс и производительность

- Палитра вынесена в `lua/ui/palette.lua`; терминал, rainbow-delimiters, render-markdown, Trouble и Kulala используют монохромные цвета.
- Стартовый экран показывает русские подписи, проекты, недавние файлы и время запуска.
- Уведомления автоматически скрываются через 2.5 с; включены плавная прокрутка и мягкая подсветка текущей области.
- При включённом `ui.auto_resize_windows` окна выравниваются при переходе и изменении размера терминала.
- Focus/Zen отключают тяжёлые функции; большие файлы не нагружают Treesitter и LSP.
- `Space p p` показывает профиль загрузки; для стабильного запуска тяжёлые плагины загружаются по событию `VeryLazy`, `ft` или команде.

## Языки и инструменты

| Языки / файлы | Сервер | Форматирование | Запуск / отладка / тесты |
| --- | --- | --- | --- |
| Shell (`sh`, Bash) | bash-language-server, ShellCheck | shfmt | `bash file`, bash-debug-adapter |
| HTML, CSS | HTML/CSS LS, Emmet | Prettier | Браузер / `WebPreview` / Firefox DAP |
| JS, TS, JSX, TSX | typescript-language-server, ESLint, Biome | Prettier | Node / tsx, js-debug-adapter; Neotest Vitest/Jest |
| C, C++ | clangd | clangd + clang-format | C17/C++20, CodeLLDB, CMake ASan/UBSan |
| C# | csharp-ls | csharp-ls | `dotnet run/build/test`, netcoredbg; Neotest .NET |
| Python | Pyright, Ruff | Ruff | выбранный Python, debugpy; Neotest Python; pytest |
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

## Команды

| Команда | Назначение |
| --- | --- |
| `:ConfigHealth` | Проверка окружения, SDK, функций и документации |
| `:ConfigInfo` | Профиль, версия Neovim, путь конфигурации |
| `:ConfigBackup` | Создать архив конфигурации |
| `:ConfigBackups` | Показать архивы |
| `:ConfigRestore [архив]` | Восстановить конфигурацию (с подтверждением и страховочной копией) |
| `:Lazy`, `:Lazy sync`, `:Lazy update`, `:Lazy restore` | Управление плагинами |
| `:Mason`, `:MasonToolsInstall` | Управление инструментами |
| `:RunProject`, `:BuildProject`, `:CheckProject`, `:TestProject`, `:CleanProject`, `:ProjectInfo` | Проектные действия |
| `:ProjectPick`, `:ProjectRecent`, `:ProjectFavorite`, `:ProjectSaveSession`, `:ProjectClose`, `:ProjectTerminal` | Проекты |
| `:PythonSelectEnv` | Выбрать Python-окружение |
| `:WebPreview`, `:WebPreviewStop` | Предпросмотр статического сайта |
| `:MarkdownPreview`, `:MarkdownPreviewToggle`, `:MarkdownPreviewStop` | Предпросмотр Markdown в браузере |
| `:checkhealth`, `:checkhealth vim.lsp` | Диагностика Neovim и LSP |

## Обслуживание и восстановление

- Резервные копии хранятся в `~/.local/state/nvim/config-backups/`; по умолчанию сохраняются последние 15, страховочные `prerestore-*` не удаляются автоматически.
- Архив создаётся перед `:Lazy update`, `:Lazy sync`, перед восстановлением и по `Space p B` / `:ConfigBackup`.
- Для восстановления распакуйте архив вручную или выполните `:ConfigRestore`, затем `:Lazy restore`.
- `scripts/generate-keymaps.lua` формирует `KEYMAPS.generated.md` из активной сессии, `scripts/check-keymaps.lua` проверяет покрытие `KEYMAPS.md`.

```bash
NVIM_NO_RESTORE=1 nvim --headless -u init.lua \
  -c "luafile scripts/generate-keymaps.lua" -c "qa!"
NVIM_NO_RESTORE=1 nvim --headless -u init.lua \
  -c "luafile scripts/check-keymaps.lua" -c "qa!"
```

## Переменные окружения

| Переменная | Действие |
| --- | --- |
| `NVIM_PROFILE` | Профиль: `minimal`, `web`, `systems`, `backend`, `full` |
| `NVIM_ASCII=1` | Текстовые иконки вместо Nerd Font |
| `NVIM_DISCORD=1` | Интеграция Discord |
| `NVIM_NO_RESTORE=1` | Не восстанавливать сессию каталога |
| `OBSIDIAN_VAULT` | Каталог заметок для необязательного Obsidian |
| `LAZY` | Путь к lazy.nvim |

## Необязательные плагины

`hardtime.nvim` и `obsidian.nvim` выключены по умолчанию. Включите их в `lua/local.lua`:

```lua
return {
  optional = { hardtime = true, obsidian = true },
}
```

`presence.nvim` включается через `NVIM_DISCORD=1`.
