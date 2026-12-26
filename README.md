# Neovim · AstroNvim 6

Персональная конфигурация Neovim на базе [AstroNvim 6](https://github.com/AstroNvim/AstroNvim) и [lazy.nvim](https://github.com/folke/lazy.nvim). Тёмная монохромная палитра, русская раскладка в нормальном режиме, LSP, форматирование при сохранении, отладка, тесты, задачи сборки и собственные инструменты рабочего пространства.

- Репозиторий: <https://github.com/MichaelAry/nvim>
- Полный справочник сочетаний клавиш: [KEYMAPS.md](KEYMAPS.md)
- Основная клавиша-лидер: `Space`, локальная — `,`

## Возможности

- **Рабочее пространство**: Focus, Zen и Zoom с центрированной колонкой до 104 символов; проводник справа; стартовый экран и восстановление сессии каталога.
- **Поиск и навигация**: Snacks Picker, Flash, Harpoon, Aerial, Treesitter-контекст, поиск и замена Grug-far, история недавних копирований.
- **Разработка**: LSP через AstroLSP, дополнение Blink, форматирование при сохранении, отладка DAP, запуск и сборка текущего файла через Overseer, тесты Neotest.
- **Языки**: Bash, HTML/CSS, JavaScript/TypeScript/JSX/TSX, C/C++, C#, Python, Java, Rust, Go, Lua, Dockerfile, YAML/Compose, JSON/JSONC, TOML, Markdown, SQL, LaTeX.
- **Git**: LazyGit, Gitsigns, Diffview с разрешением конфликтов через `,`.
- **Оформление**: монохромная тема `astrodark`, адаптивная строка состояния, русские подписи в which-key, ASCII-режим без Nerd Font, необязательная интеграция Discord.

## Требования

- **Neovim 0.11+** (AstroNvim 6). Конфигурация проверена на Neovim 0.13; отдельные возможности мультикурсоров доступны только на 0.13+.
- **Git**, компилятор C, `ripgrep` — для установки плагинов, Treesitter и поиска.
- **Node.js с npm**, **Python**, **Go**, **Rust** (с `rustfmt` и `rust-src`), **JDK**, **.NET SDK** — для соответствующих языков и инструментов.
- **Nerd Font** желателен. Без него запускайте `NVIM_ASCII=1 nvim`: иконки заменяются текстовыми обозначениями.
- **Firefox** — для отладки веб-страниц.
- Для LaTeX нужен `pdflatex`.

Плагины и большинство LSP-серверов, форматтеров и отладчиков ставятся через [lazy.nvim](https://github.com/folke/lazy.nvim) и [Mason](https://github.com/mason-org/mason.nvim). Тяжёлые SDK и отдельные программы лежат вне репозитория, в `~/.local/share/nvim/sdk`, и подключаются файлом [lua/toolchains.lua](lua/toolchains.lua).

## Установка

### Новая машина

```bash
git clone https://github.com/MichaelAry/nvim.git ~/.config/nvim
nvim
```

При первом запуске lazy.nvim установится и подтянет плагины. Затем выполните в Neovim:

```vim
:Lazy restore
:MasonToolsInstall
:checkhealth
:checkhealth vim.lsp
```

`:Lazy restore` фиксирует версии плагинов по [lazy-lock.json](lazy-lock.json). `:MasonToolsInstall` устанавливает недостающие инструменты из списка в [lua/plugins/mason.lua](lua/plugins/mason.lua).

### Локальные SDK

Эти каталоги не входят в git и переносятся отдельно:

| Путь в `~/.local/share/nvim/sdk` | Назначение |
| --- | --- |
| `bin/` | LazyGit, cargo-nextest и другие локальные бинарники |
| `node/node_modules/.bin/` | `tsx`, TypeScript |
| `jdk/` | JDK для Java и JDT LS |
| `dotnet/` | .NET SDK для C# и отладки |
| `jdtls/` | Локальная сборка Eclipse JDT LS |
| `latexindent/lib/` | Совместимая `libcrypt` для Fedora |

[toolchains.lua](lua/toolchains.lua) добавляет эти пути только в окружение Neovim и его дочерних процессов, не меняя login shell.

## Структура репозитория

| Путь | Назначение |
| --- | --- |
| [init.lua](init.lua) | Точка входа: lazy.nvim, `toolchains`, `lazy_setup`, `polish` |
| [lua/lazy_setup.lua](lua/lazy_setup.lua) | Настройка lazy.nvim, импорт AstroNvim и локальных плагинов |
| [lua/toolchains.lua](lua/toolchains.lua) | Подключение локальных SDK из `~/.local/share/nvim/sdk` |
| [lua/polish.lua](lua/polish.lua) | Filetype-правила, `langmap`, автокоманды, `:ConfigBackup` |
| [lua/plugins/astrocore.lua](lua/plugins/astrocore.lua) | Базовые опции, диагностика, автокоманды и общие клавиши |
| [lua/plugins/astrolsp.lua](lua/plugins/astrolsp.lua) | LSP-серверы, форматирование и настройки отдельных серверов |
| [lua/plugins/astroui.lua](lua/plugins/astroui.lua) | Монохромная палитра, тема и подсветка |
| [lua/plugins/shortcuts.lua](lua/plugins/shortcuts.lua) | Дополнительные клавиши: Flash, Harpoon, запуск, тесты, Git |
| [lua/plugins/which-key.lua](lua/plugins/which-key.lua) | Русские подписи и оформление подсказок |
| [lua/plugins/interface.lua](lua/plugins/interface.lua) | Стартовый экран, строка состояния, Neo-tree справа |
| [lua/plugins/workbench.lua](lua/plugins/workbench.lua) | Flash, Harpoon, Grug-far, Diffview, Overseer, Neotest, контекст |
| [lua/plugins/debug.lua](lua/plugins/debug.lua) | Адаптеры и конфигурации DAP |
| [lua/plugins/completion.lua](lua/plugins/completion.lua) | Настройки Blink |
| [lua/plugins/mason.lua](lua/plugins/mason.lua) | Список инструментов Mason |
| [lua/plugins/none-ls.lua](lua/plugins/none-ls.lua) | Форматтеры Prettier и shfmt |
| [lua/plugins/user.lua](lua/plugins/user.lua) | mini.surround, mini.align, mini.splitjoin, Gitsigns |
| [lua/plugins/treesitter.lua](lua/plugins/treesitter.lua) | Дополнительные парсеры Treesitter |
| [lua/plugins/zen.lua](lua/plugins/zen.lua) | Оформление Focus, Zen и Zoom |
| [lua/workbench/](lua/workbench/) | Режимы, сессии, история копирований, запуск и Python |
| [lua/workbench/run.lua](lua/workbench/run.lua) | Запуск и сборка текущего файла |
| [lua/workbench/mode.lua](lua/workbench/mode.lua) | Focus, Zen и Zoom |
| [lua/workbench/session.lua](lua/workbench/session.lua) | Восстановление сессий и резервные архивы |
| [lua/workbench/history.lua](lua/workbench/history.lua) | История недавних `y` |
| [lua/workbench/python.lua](lua/workbench/python.lua) | Поиск Python из `.venv`, `venv` или активной среды |
| [lua/workbench/labels.lua](lua/workbench/labels.lua) | Русские подписи для which-key и поиска клавиш |
| [KEYMAPS.md](KEYMAPS.md) | Полный справочник сочетаний клавиш |
| [AGENTS.md](AGENTS.md), [docs/agent/](docs/agent/) | Рабочие заметки и служебная документация проекта |

## Как устроена конфигурация

### Запуск

1. `init.lua` проверяет и при необходимости клонирует lazy.nvim.
2. `lua/toolchains.lua` добавляет локальные SDK в `PATH` и переменные окружения.
3. `lua/lazy_setup.lua` подключает AstroNvim 6, `lua/community.lua` и все файлы из `lua/plugins/`.
4. `lua/polish.lua` настраивает filetype-правила, раскладку и автокоманды.

### Раскладка и лидер

- `Space` — основная клавиша-лидер. Нажмите её и подождите: which-key покажет доступные команды с русскими подписями.
- `,` — локальная клавиша-лидер. Используется, в частности, Diffview, чтобы не конфликтовать с `Space b` и `Space e`.
- `Space ?` открывает поиск по всем сочетаниям, `Space f k` — список клавиш в picker.
- В нормальном режиме русские буквы соответствуют физическим клавишам QWERTY: например, `оо` перемещает курсор на две строки вниз. Раскладка при вводе текста сохраняется.

### Focus, Zen и Zoom

- `Space Z` — **Focus**: центрирует текст до 104 символов, включает перенос длинных строк и скрывает номера, знаки и направляющие отступов.
- `Space z` или `Space u Z` — **Zen**: то же оформление плюс отключение диагностики, дополнения, автоматических сигнатур, подсказок типов, CodeLens, закреплённого контекста и виртуальных строк. Автоформатирование продолжает работать.
- `Space u z` — **Zoom**: разворачивает окно без потери номеров строк и оформления.
- Повторите сочетание или выполните `:close`, чтобы вернуться. Дерево отступов и подсветка ссылок в Focus/Zen отключаются.
- В обычных окнах перенос включён для Markdown, текста и сообщений коммита; переключатель — `Space u w`.

### Буферы, сессии и черновики

- Запуск `nvim` без файлов в каталоге проекта восстанавливает сохранённую сессию каталога; домашний каталог исключён. Отключить восстановление: `NVIM_NO_RESTORE=1 nvim`.
- `Space .` открывает или закрывает черновик текущего проекта, `Space f .` — список черновиков.
- `Space S .` возвращает сессию текущего каталога, `Space S l` — последнюю сессию, `Space S s` / `Space S S` сохраняют сессию / сессию каталога.
- Пакетные и headless-запуски не перезаписывают последнюю интерактивную сессию.
- Автосохранение сессии происходит при выходе; сессии хранятся отдельно от конфигурации.

### История копирований

История хранит в памяти до 40 фрагментов, скопированных командой `y` внутри Neovim. Она пропускает файлы `.env*`, служебные буферы и буферы с `vim.b.private = true`, а также слишком крупные фрагменты. `Space y y` вставляет выбранный фрагмент, `Space y c` очищает историю. Стандартные регистры Neovim, ShaDa и системный буфер обмена работают независимо.

### LSP и форматирование

- Серверы подключаются через AstroLSP; Mason автоматически включает установленные серверы.
- Автоформатирование включено при сохранении. Для больших файлов AstroCore отключает тяжёлые функции: порог — **1 МиБ** и **30 000 строк**, а также очень длинные строки.
- Таймаут форматирования — 2500 мс.
- Встроенное форматирование отключено у серверов, которые дублировали бы внешние форматтеры: `lua_ls`, `bashls`, `ts_ls`, `html`, `cssls`, `jsonls`, `yamlls`, `docker_compose_language_service`, `pyright`.
- Форматирование: StyLua для Lua, shfmt для Shell, Prettier для веба/YAML/JSON/Markdown, Ruff для Python, clangd с clang-format для C/C++, rustfmt через rust-analyzer, gofumpt через gopls, Taplo для TOML, latexindent для LaTeX.
- `Space l f` форматирует файл или выделение, если сервер поддерживает диапазоны. `Space u f` / `Space u F` переключают автоформатирование буфера / глобально.
- Большие файлы и длинные строки обрабатываются без Treesitter и LSP-подсказок, чтобы редактор оставался отзывчивым.

### Запуск, сборка, отладка и тесты

- `F8` или `Space r r` сохраняет файл и запускает его через Overseer.
- `Space r b` собирает файл или проверяет синтаксис/типы.
- `Space r p` выбирает задачу проекта Overseer, `Space r t` открывает список задач, `Space r a` — действия с задачей.
- Для C и C++ используются C17 и C++20 с отладочными символами. CodeLLDB предлагает путь к собранной программе в кэше Neovim; в сложных проектах выбирайте задачу сборки через `Space r p`.
- Java запускает отдельный файл, а JDT LS находит классы с `main` для отладки. JDK 25, .NET SDK 10 и JDT LS 1.64 на этой машине размещены в `~/.local/share/nvim/sdk/{jdk,dotnet,jdtls}`. Сборка JDT LS взята из [Eclipse Milestones](https://download.eclipse.org/jdtls/milestones/1.64.0/) и обновляется отдельно от Mason.
- Для C# выбирайте собранную DLL; Rust использует Cargo при наличии манифеста, Go запускает пакет внутри модуля, C# ищет ближайший проект.
- JS запускается через Node, TS и JSX через `tsx`. HTML открывается в браузере, для CSS используется соседний `index.html`. В отладчике можно указать URL для Firefox.
- Python-сервер, запуск, отладчик и Neotest ищут `.venv` и `venv` в проекте, затем активную среду Python или Conda.
- Pyright, TypeScript, gopls и clangd предлагают импорты или заголовки при дополнении.
- Neotest подключает адаптеры Python, Go, Rust, .NET, Vitest и Jest. Для запуска нужны зависимости соответствующего проекта.
- Для точных путей заголовков и флагов C/C++ используйте `compile_commands.json`. Java получает отдельный рабочий каталог для каждого корня проекта.

### Оформление и интерфейс

- Палитра задаётся в [lua/plugins/astroui.lua](lua/plugins/astroui.lua); тема — `astrodark`.
- Цветовые образцы CSS отключены (`nvim-highlight-colors`). Первые 16 цветов встроенного терминала монохромны; внешние программы могут выводить собственные RGB-цвета.
- Проводник Neo-tree открывается справа шириной 34 колонки. В дереве `P` включает предпросмотр, `Ctrl-p` переводит в него курсор.
- Стартовый экран показывает команды, недавние файлы текущего каталога и быстрый переход к проектам (`p`).
- Строка состояния скрывает второстепенные блоки при уменьшении ширины окна: Git-ветка, изменения, LSP и виртуальное окружение показываются начиная с определённой ширины.

## Языки и инструменты

| Языки / файлы | Сервер | Форматирование | Запуск и отладка / тесты |
| --- | --- | --- | --- |
| Shell (`sh`, Bash) | bash-language-server, ShellCheck | shfmt | `bash file`, bash-debug-adapter |
| HTML, CSS | HTML/CSS Language Server, Emmet | Prettier | Браузер / Firefox debug adapter |
| JS, TS, JSX, TSX | typescript-language-server | Prettier | Node / tsx, js-debug-adapter; Neotest Vitest, Jest |
| C, C++ | clangd | clangd + clang-format | C17 / C++20, CodeLLDB |
| C# | csharp-ls | csharp-ls | `dotnet run/build`, netcoredbg; Neotest .NET |
| Python | Pyright, Ruff | Ruff | Python из проекта, debugpy; Neotest Python |
| Java | Eclipse JDT LS | JDT LS | `java file`, `javac`; java-debug-adapter |
| Rust | rust-analyzer | rustfmt через rust-analyzer | `cargo run/build`, CodeLLDB; Neotest Rust |
| Go | gopls | gopls + gofumpt | `go run/build`, delve; Neotest Go |
| Lua | lua-language-server | StyLua | — |
| Dockerfile | dockerls | dockerls | — |
| YAML, Docker Compose | yamlls, Compose Language Service | Prettier | — |
| JSON, JSONC | jsonls | Prettier | — |
| TOML | Taplo | Taplo | — |
| Markdown | Marksman | Prettier | — |
| SQL | sqls | sqls | — |
| LaTeX | TexLab | latexindent | `pdflatex` |

Открывайте C# внутри проекта с `.csproj`, `.sln` или `.slnx`, Rust — в каталоге Cargo. Для Java файл должен быть внутри проекта, а JDT LS сам определяет корень по `mvnw`, `gradlew`, `settings.gradle`, `.git`, `pom.xml`, `build.gradle` или `build.xml`.

### Установленные инструменты Mason

`firefox-debug-adapter`, `dockerfile-language-server`, `docker-compose-language-service`, `yaml-language-server`, `json-lsp`, `taplo`, `marksman`, `texlab`, `sqls`, `codelldb`, `netcoredbg`, `delve`, `js-debug-adapter`, `java-debug-adapter`, `bash-debug-adapter`, `latexindent`, `bash-language-server`, `shfmt`, `shellcheck`, `html-lsp`, `css-lsp`, `emmet-ls`, `typescript-language-server`, `prettier`, `clangd`, `csharp-language-server`, `gopls`, `rust-analyzer`, `pyright`, `ruff`, `debugpy`, `lua-language-server`, `stylua`, `tree-sitter-cli`. Если локальный JDT LS не найден, Mason устанавливает и `jdtls`.

Проверка сервера: откройте нужный файл и выполните `:checkhealth vim.lsp`. Список инструментов: `:Mason`, установка недостающих — `:MasonToolsInstall`.

## Клавиатура

Полный справочник со всеми режимами, группами и клавишами внутри окон — в [KEYMAPS.md](KEYMAPS.md). Краткая карта разделов:

| Клавиши | Раздел |
| --- | --- |
| `Space f` | Поиск, файлы, буферы, справка, проекты |
| `Space b` | Буферы и сортировка |
| `Space l` | Код, LSP, символы, форматирование |
| `Space g` | Git, LazyGit, Diffview |
| `Space d` | Отладка |
| `Space r` | Запуск, сборка, задачи Overseer |
| `Space T` | Тесты Neotest |
| `Space t` | Терминал ToggleTerm |
| `Space S` | Сессии |
| `Space u` | Настройки и переключатели |
| `Space x` | Диагностика, quickfix, location list |
| `Space m` | Закладки Harpoon и мультикурсоры |
| `Space y` | Копирование пути и история копирований |
| `Space p` | Плагины, Mason, профилирование, резервная копия |
| `Space a` | Выравнивание |
| `Space ?` | Поиск по сочетаниям клавиш |

## Резервные копии и обслуживание

- `Space p B` или `:ConfigBackup` создаёт архив конфигурации и версий плагинов в `~/.local/state/nvim/config-backups/`. Архив также создаётся перед `:Lazy update` и `:Lazy sync`.
- Для восстановления распакуйте нужный архив в каталог конфигурации и выполните `:Lazy restore`. SDK, проекты и сессии хранятся отдельно.
- `Space p p` показывает время загрузки плагинов (`:Lazy profile`).
- `Space p s` открывает панель Lazy, `Space p S` синхронизирует плагины, `Space p U` обновляет, `Space p u` проверяет обновления, `Space p a` обновляет Lazy и Mason.
- `Space p i` устанавливает плагины, `Space p m` открывает Mason, `Space p M` обновляет инструменты Mason, `Space p B` делает резервную копию.
- `Space l i` открывает `:checkhealth vim.lsp`.
- Плагины восстанавливаются через `:Lazy restore`. SDK и программы вне каталога конфигурации нужно перенести отдельно или установить на новой машине.

## Переменные окружения

| Переменная | Действие |
| --- | --- |
| `NVIM_ASCII=1` | Заменить Nerd Font иконки текстовыми обозначениями |
| `NVIM_DISCORD=1` | Включить интеграцию Discord (presence.nvim) |
| `NVIM_NO_RESTORE=1` | Не восстанавливать сессию каталога при запуске |
| `LAZY` | Переопределить путь к lazy.nvim |

## Полезные команды

| Команда | Назначение |
| --- | --- |
| `:Lazy` | Панель управления плагинами |
| `:Lazy sync` / `:Lazy update` | Синхронизировать / обновить плагины |
| `:Lazy restore` | Восстановить версии из `lazy-lock.json` |
| `:Mason` | Панель инструментов |
| `:MasonToolsInstall` | Установить отсутствующие инструменты |
| `:ConfigBackup` | Создать архив конфигурации |
| `:Neotree toggle` | Переключить проводник |
| `:checkhealth` / `:checkhealth vim.lsp` | Диагностика Neovim и LSP-серверов |
| `:Lazy profile` | Профиль времени загрузки плагинов |
