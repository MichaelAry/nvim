# Интегрированное рабочее пространство Neovim

Документ описывает расширение существующей конфигурации Neovim (AstroNvim 6 + lazy.nvim) для программирования, чтения PDF и документов, просмотра изображений, работы с браузером, заметками Obsidian/Markdown, математикой и LaTeX.

Расширение построено по аддитивному принципу: существующие плагины, цвета, интерфейс, отображения клавиш и настройки сохранены; новые возможности подключаются отдельными модулями и настройками.

## 1. Реализованные возможности

- **Встроенный браузер, два режима**:
  - графический браузер **shoji** (WebKit/WPE) внутри буфера/сплита Neovim: HTML, CSS, JavaScript, изображения, клики мышью, клавиатура, ввод в поля форм, прокрутка, переходы по истории, адресная строка, локальные HTML-файлы, локальные серверы, HTTP/HTTPS;
  - лёгкий текстовый браузер **lynx** в terminal-буфере (если появится `w3m`, он выбирается автоматически раньше lynx; поддерживается также `elinks`).
- **PDF-ридер с графическим рендерингом** через `pdfreader.nvim` + расширение `lua/workspace/pdf.lua`: асинхронный рендеринг страниц через Poppler `pdftoppm` в PNG, ограниченный кеш, запоминание позиции и режима, закладки, оглавление, поиск по документу, тёмный/светлый/текстовый режимы, масштабирование, fit-to-window/fit-to-width, недавние документы, внешний просмотрщик.
- **Просмотр изображений** через уже установленный `snacks.nvim` image: PNG, JPEG, WebP, GIF, SVG, BMP, TIFF, AVIF и существующие форматы Snacks; inline-изображения в Markdown, масштабирование, fit-to-window, корректная очистка при закрытии буфера.
- **Просмотр документов**: PDF, TXT, Markdown, EPUB, HTML, DOCX, ODT, RTF, CSV, JSON, XML, YAML. Офисные форматы конвертируются асинхронно через `pandoc` в read-only preview-буфер; исходные файлы не изменяются, макросы и скрипты не исполняются.
- **Markdown и Obsidian**: существующий `render-markdown.nvim` дополнен inline-изображениями/формулами Snacks; Obsidian-плагин `obsidian-nvim/obsidian.nvim` включён для существующего vault (автоопределение `~/Documents/Main` или `OBSIDIAN_VAULT`), UI-эффекты Obsidian отключены для сохранения текущей монохромной темы; ссылки, wiki-ссылки, вложения PDF/изображений открываются через `DocumentOpenUnderCursor`.
- **Математика и LaTeX**: существующие VimTeX/TexLab/TeX Live расширены интегрированным просмотрщиком PDF; компиляция `latexmk` (установлен пользовательский лёгкий скрипт `latexmk` + `sigtrap.pm`), автоматическое обновление PDF после успешной компиляции, сохранение читаемой страницы, placeholder при отсутствии PDF; shell escape не включается.
- **Рабочие пространства**: `:StudyWorkspace`, `:ResearchWorkspace`, `:DevWorkspace`, `:LatexWorkspace` создают новые вкладки, не затрагивая существующие окна; параметры направления/размера сплитов настраиваются.
- **Интеграция с файловыми менеджерами**: открытие PDF/изображений/офисных документов через штатный `:edit` из Neo-tree/Oil/Snacks Picker работает через существующие `BufReadCmd`/`BufEnter` обработчики; поведение Enter не переопределяется глобально.
- **Диагностика**: `:checkhealth workspace`.
- **Безопасность**: аргументы внешних процессов передаются массивами (`vim.system`/`jobstart`), без склейки shell-команд; URL и локальные файлы нормализуются; контейнер shoji запускается без privileged-режима, без Docker socket, с `--cap-drop ALL`, `--no-new-privileges`, ограничением памяти/процессов, read-only монтированием каталога документа (или копии файла для `$HOME`), `--network none` для локальных файлов.

Статусы проверки:
- Графический PDF-рендеринг, просмотр изображений, inline-изображения/формулы Markdown, графический браузер shoji (HTML/JS/локальный файл) — проверены визуально в kitty под тестовым Weston (скриншоты, подсчёт цветных пикселей).
- Текстовый браузер, команды, состояние/закладки/поиск PDF, конвертация DOCX, markdown-ссылки, LaTeX-компиляция и refresh, checkhealth — проверены headless/автотестами.
- Интерактивные picker-диалоги, внешние приложения (`xdg-open`) и часть сценариев (например, ввод в формы на удалённых сайтах, интерактивное изменение размера окна) требуют ручной проверки — см. раздел 18.

## 2. Архитектура

Новые файлы конфигурации:

| Путь | Назначение |
| --- | --- |
| `lua/workspace/init.lua` | Идемпотентная инициализация расширения |
| `lua/workspace/utils.lua` | Безопасные пути, кеши, нормализация URL, внешнее открытие, picker-хелперы |
| `lua/workspace/browser.lua` | Графический (shoji) и текстовый (w3m/lynx/elinks) браузеры, история недавних URL |
| `lua/workspace/pdf.lua` | Интеграция pdfreader.nvim: патчи состояния/валидации/рендеринга, команды, асинхронный Poppler-кеш, поиск |
| `lua/workspace/documents.lua` | Единое открытие/предпросмотр документов, pandoc-конвертация, Markdown-ссылки и вложения |
| `lua/workspace/images.lua` | Хуки/масштабирование Snacks image, блокировка удалённых изображений |
| `lua/workspace/latex.lua` | Интеграция VimTeX: путь PDF, событие успешной компиляции, placeholder |
| `lua/workspace/layouts.lua` | Команды рабочих пространств |
| `lua/workspace/commands.lua` | Все пользовательские команды |
| `lua/workspace/keymaps.lua` | Глобальные отображения `<Leader>s...` |
| `lua/workspace/health.lua` | `:checkhealth workspace` |
| `lua/plugins/browser.lua` | lazy-спецификация `kunalkushwaha/shoji` |
| `lua/plugins/pdf.lua` | lazy-спецификация `r-pletnev/pdfreader.nvim` и его настройка |
| `lua/plugins/workspace.lua` | Добавление новых клавиш в AstroCore без перезаписи существующих |
| `autoload/vimtex/view/workspace.vim` | Адаптер VimTeX viewer для интегрированного PDF-ридера |
| `scripts/shoji-container/Dockerfile` | Воспроизводимая сборка контейнера shoji |
| `scripts/shoji-launcher.sh` | Исходник пользовательского launcher `~/.local/bin/shoji` |
| `docs/nvim-workspace.md` | Данная документация |

Изменённые существующие файлы (минимальные точечные правки):
- `lua/core/profiles.lua` — секция `workspace` в defaults, `optional.obsidian = true`;
- `lua/plugins/interface.lua` — расширение `snacks.nvim` image (форматы без PDF, SVG/TIFF, doc/math inline, resolver удалённых изображений);
- `lua/plugins/tools.lua` — VimTeX viewer `workspace`, fallback-компилятор `generic` при отсутствии `latexmk`;
- `lua/plugins/editor.lua` — Obsidian-плагин переведён на поддерживаемый fork `obsidian-nvim/obsidian.nvim`, автоопределение vault, `ui.enabled=false`;
- `lua/plugins/shortcuts.lua` — исправлен вызов URL-кодирования в существующем MDN-поиске (`vim.fn.urlencode` отсутствует в Neovim 0.13);
- `lua/polish.lua` — добавлен вызов `require("workspace").setup()`;
- `lazy-lock.json` — закреплены три новых плагина;
- `README.md`, `KEYMAPS.md` — ссылки и краткая справка.

Патчи pdfreader.nvim выполняются во время выполнения из `lua/workspace/pdf.lua` — исходники плагина в `~/.local/share/nvim/lazy/pdfreader.nvim` не изменяются.

## 3. Установленные зависимости

Системные пакеты через `dnf`/`sudo` **не устанавливались** (sudo недоступен). Использованы уже установленные компоненты и пользовательские артефакты:

Уже было установлено и используется:
- Neovim 0.13.0, kitty 0.51.1, Docker 29.10, Wayland/GNOME;
- lynx 2.9.3 (текстовый браузер), `w3m`/`elinks` отсутствуют;
- poppler-utils 26.08.0: `pdftoppm`, `pdftotext`, `pdfinfo`, `pdftohtml`;
- ImageMagick 7.1.2 (`magick`), Ghostscript 10.07;
- `pandoc` 3.7.0.2, `pdflatex`/`xelatex`/`lualatex`/`bibtex` (TeX Live 2026);
- `libreoffice` (не используется автоматически), `antiword`, `xdg-open`;
- плагины: `snacks.nvim`, `telescope.nvim`, `render-markdown.nvim`, `markdown-preview.nvim`, `vimtex`, `oil.nvim`, `neo-tree.nvim`, `toggleterm.nvim`, `plenary.nvim` и др.

Установлено в рамках задачи:
- lazy-плагины:
  - `kunalkushwaha/shoji` — commit `ee65c527bcb2f791631496154878318652e7c391` (Neovim-модуль `nvim/lua/shoji.lua`);
  - `r-pletnev/pdfreader.nvim` — commit `f8c067648b0c0d332a8d241111787a6b4d7ba061`;
  - `obsidian-nvim/obsidian.nvim` — commit `1e8bf4169f4290e496185a0583ae8bd3ab537d5c` (поддерживаемый community fork).
- пользовательские артефакты:
  - Docker-образ `shoji:0.4.0` (Debian testing runtime, checksum-verified release binary v0.4.0, sha256 `c2c52e4b74abd15f627c471d00ca740401f458fb8f82a830bc4f474db4bf00ba`);
  - `~/.local/bin/shoji` — launcher контейнера;
  - `~/.local/bin/latexmk` + `~/.local/share/latexmk/{latexmk,perl5/sigtrap.pm}` — лёгкий пользовательский `latexmk` 4.90 из Fedora-пакета `latexmk` + `perl-sigtrap` (без установки TeX-дистрибутива);
  - каталоги кеша/состояния создаются автоматически: `~/.cache/nvim/workspace/{pdf,documents}`, `~/.local/state/nvim/workspace/browser`.

### 3.1 Воспроизведение установки

Плагины восстанавливаются из lock-файла (без обновления существующих плагинов):

```vim
:Lazy restore
```

Пользовательские артефакты (без `sudo` и без системных пакетов):

```bash
# Launcher контейнерного shoji
install -m 755 /home/michael/.config/nvim/scripts/shoji-launcher.sh ~/.local/bin/shoji

# Docker-образ (Debian testing runtime + проверенный релиз shoji v0.4.0)
docker build -t shoji:0.4.0 /home/michael/.config/nvim/scripts/shoji-container

# Проверка контейнера
docker run --rm shoji:0.4.0 --help
```

`latexmk` и `sigtrap.pm` необязательны для базовой работы (при их отсутствии используется fallback `generic` + `pdflatex`); они были извлечены пользовательски из Fedora-пакетов `latexmk` и `perl-sigtrap` в `~/.local/share/latexmk` с обёрткой `~/.local/bin/latexmk`. Для повторения на другой машине можно установить `latexmk` обычным способом для дистрибутива либо оставить fallback `pdflatex`.

Примечание: для нативного запуска shoji в `/tmp` проверялась возможность использования WPE WebKit из стороннего репозитория Terra, но в постоянную установку она не включалась: официальный Fedora-репозиторий WPE WebKit 2.54 не содержит, а upstream shoji для Fedora рекомендует Docker-образ. Контейнер — официально поддерживаемый способ. Размер локального образа `shoji:0.4.0` — около 1.1 ГБ.

## 4. Добавленные плагины

| Плагин | Назначение | Загрузка |
| --- | --- | --- |
| `kunalkushwaha/shoji` | Графический браузер в буфере Neovim через kitty graphics + unicode placeholders + `nvim_ui_send` | только при первом `:BrowserGUI` / графическом `:Browser`; процесс браузера не стартует при запуске Neovim |
| `r-pletnev/pdfreader.nvim` | Состояние PDF, закладки, оглавление, picker-интеграция | по событиям `BufReadPre *.pdf` / `BufEnter *.pdf` |
| `obsidian-nvim/obsidian.nvim` | Obsidian vault, backlinks, wiki-ссылки, дополнение | `ft = "markdown"`, `enabled = config.optional.obsidian` |

## 5. Расширенные существующие плагины

- **`snacks.nvim`**: расширена секция `image` в `lua/plugins/interface.lua`:
  - включено inline-отображение изображений и математики в документах (`doc.enabled`, `math.enabled`);
  - форматы: `png, jpg, jpeg, gif, bmp, webp, tiff, tif, svg, heic, avif, mp4, mov, avi, mkv, webm, icns`;
  - `pdf` исключён из image-форматов, чтобы не конфликтовать с pdfreader.nvim;
  - удалённые изображения в Markdown блокируются, пока не включено `workspace.images.allow_remote = true`; вместо сетевой загрузки подставляется локальный placeholder и однократное уведомление;
  - хуки в `workspace/images.lua` добавляют масштабирование/закрытие для буферов изображений, не создавая второго `setup`.
- **`render-markdown.nvim`**: существующая конфигурация сохранена; заголовки, таблицы, код, чекбоксы, callout'ы, ссылки и wiki-ссылки работают совместно с inline-изображениями/формулами Snacks.
- **`markdown-preview.nvim` / `workbench/web.lua`**: сохранены без изменений; `:MarkdownPreview` по-прежнему работает как внешний HTML-предпросмотр, а новый браузер используется через `:Browser` / `DocumentPreview` для HTML.
- **`vimtex`**: `g:vimtex_view_method = "workspace"` (адаптер `autoload/vimtex/view/workspace.vim`), `g:vimtex_view_automatic` управляется `workspace.latex.auto_preview`; при отсутствии `latexmk` используется валидный `generic` с `pdflatex`, а не несуществующий метод `pdflatex` (исправлена существующая ошибка).
- **`obsidian.nvim`**: существующая опциональная спецификация заменена на поддерживаемый fork, путь vault определяется автоматически (`OBSIDIAN_VAULT`, затем `~/Documents/Main/.obsidian`, затем `~/notes`), UI Obsidian отключён (`ui.enabled = false`), чтобы не конфликтовать с render-markdown и не менять палитру.
- **`telescope.nvim`**: используется для закладок/оглавления/недавних PDF/поиска по PDF (через pdfreader и `workspace/pdf.lua`).
- **`oil.nvim` / `neo-tree.nvim`**: не изменялись; открытие файлов через них использует стандартные `BufReadCmd`/`BufEnter` обработчики.

## 6. Использование браузера

### Графический браузер (shoji)

Требования: kitty или Ghostty (kitty graphics + unicode placeholders), Neovim с `nvim_ui_send` (0.13), Docker, образ `shoji:0.4.0`, launcher `~/.local/bin/shoji` (или `workspace.browser.graphical.shoji_bin`).

```vim
:BrowserGUI https://example.com
:BrowserGUI /path/to/local.html
:Browser https://example.com        " при backend=auto в kitty откроет shoji
```

В буфере shoji:
- `j`/`k`, `Ctrl-d`/`Ctrl-u`, `gg`/`G` — прокрутка;
- `b`/`f` — назад/вперёд, `r` — перезагрузить;
- `o` — ввести адрес, `i` — принудительный ввод текста;
- клик по полю формы включает ввод; `Esc` выходит из поля;
- `q` — закрыть страницу (останавливает контейнер);
- `:BrowserReload`, `:BrowserBack`, `:BrowserForward`, `:BrowserClose` работают и для активного буфера.

Локальные файлы открываются в режиме `--offline` (`--network none`), каталог файла монтируется read-only в `/work`; для файла непосредственно в `$HOME` копируется только сам файл во временный каталог (без монтирования домашнего каталога). Для `localhost`/`127.0.0.1` контейнер получает `--network host`, чтобы быть доступным локальному dev-серверу; для остальных URL — обычная сеть Docker.

Безопасность контейнера: `--rm`, `--cap-drop ALL`, `--security-opt no-new-privileges`, `--pids-limit 512`, `--memory 2g`, без Docker socket, без privileged, без домашнего каталога. WebKit внутри upstream-контейнера работает с отключённым внутренним bubblewrap sandbox (ограничение upstream: в непривилегированном контейнере namespace-песочница не запускается); изоляция обеспечивается контейнером. Это экспериментальная функция.

Ограничения shoji: нет контекстного меню, вкладок браузера, загрузок файлов, WebGL/видеозахвата; не поддерживается tmux; `shoji ctl --name` из хост-системы не достигает control-сокета внутри контейнера; кадры передаются inline (`SHOJI_FRAMES=inline`), поэтому upstream-режим temp-file frames внутри контейнера не используется (это ожидаемо для контейнера). При закрытии буфера stdin закрывается, контейнер завершается; при выходе Neovim все shoji-буферы отключаются через `VimLeavePre`.

### Текстовый браузер

```vim
:BrowserText https://example.com
:BrowserText /path/to/local.html
:BrowserText
```

Выбор браузера: `w3m` → `lynx` → `elinks` (или `workspace.browser.text_browser`). В текущей системе установлен lynx. В terminal-буфере:
- `Ctrl-\ Ctrl-n` — вернуться в normal mode Neovim;
- нормальный режим: `q` закрыть, `i`/`Enter` вернуться к вводу, `r` перезагрузить, `h`/`←` назад, `l`/`→` вперёд/переход по ссылке, `/` поиск по странице;
- в terminal mode все клавиши уходят lynx (стрелки, ссылки, поиск, история, `q` lynx).

При закрытии буфера/выходе Neovim job lynx останавливается через `jobstop`; осиротевших процессов нет.

### Команды браузера

| Команда | Действие |
| --- | --- |
| `:Browser [url\|file]` | Открыть в текущем окне с backend по умолчанию (`auto` → графический в kitty, иначе текстовый) |
| `:BrowserSplit [url\|file]` | Горизонтальный сплит |
| `:BrowserVSplit [url\|file]` | Вертикальный сплит |
| `:BrowserTab [url\|file]` | Новая вкладка Neovim |
| `:BrowserText [url\|file]` | Принудительно текстовый браузер |
| `:BrowserGUI [url\|file]` | Принудительно графический (при недоступности — уведомление и fallback на текстовый) |
| `:BrowserExternal [url\|file]` | Внешний браузер (`xdg-open`/`vim.ui.open`) |
| `:BrowserSearch [query]` | Поиск в интернете через `workspace.browser.search_engine`/`search_url` |
| `:BrowserOpenUnderCursor` | Открыть URL под курсором/в выделении |
| `:BrowserLocalhost [port]` | `http://127.0.0.1:<port>` (по умолчанию 3000) |
| `:BrowserReload` | Перезагрузить активную страницу |
| `:BrowserBack` / `:BrowserForward` | История назад/вперёд |
| `:BrowserClose` | Закрыть активный браузерный буфер и процесс |

Нормализация URL: `example.com`, `www.example.com`, `github.com`, `localhost:3000`, `127.0.0.1:8080`, `https://...`, `about:...`, `file://...`, существующие локальные файлы. Некорректные строки отклоняются с сообщением. Поиск выполняется только по явной команде/отображению; выделенный текст автоматически не отправляется. Дополнение команд браузера включает недавние URL и файлы.

## 7. Использование PDF-ридера

Открытие:
```vim
:PdfOpen ~/Documents/book.pdf
:e ~/Documents/book.pdf
:vsplit ~/Documents/book.pdf
:tabedit ~/Documents/book.pdf
nvim "~/Documents/Тест файл (1).pdf"
```
(кавычки в shell обязательны для пробелов/спецсимволов; внутри Neovim используется экранирование путей, включая пробелы, кириллицу, скобки, кавычки).

Рендеринг:
- фоновая асинхронная конвертация одной страницы через `pdftoppm` в PNG с DPI `workspace.pdf.render_quality` (по умолчанию 150), без блокировки event loop;
- кеш в `~/.cache/nvim/workspace/pdf`, ограничение `cache_pages` (200) и `cache_limit_mb` (256); ключ включает путь, mtime/размер PDF, номер страницы, режим и DPI; при перекомпиляции PDF кеш обновляется;
- тёмный режим: Poppler-рендер + `magick -colorspace Gray -negate` (асинхронно);
- текстовый режим: `pdftotext -layout` только для текущей страницы;
- большие документы: рендерится только запрошенная страница, не все страницы при старте; при переключении страниц предыдущие PNG удаляются из буфера и заменяются новой постановкой Snacks image.

Клавиши внутри PDF-буфера (buffer-local, с описаниями):

| Клавиша | Действие |
| --- | --- |
| `j` / `k` | Прокрутка (в текстовом режиме — перемещение курсора; в графическом — `Ctrl-e`/`Ctrl-y`) |
| `h` / `l` | Предыдущая / следующая страница |
| `n` / `p` | Следующая / предыдущая страница |
| `gg` / `G` | Первая / последняя страница |
| `+` / `-` | Увеличить / уменьшить масштаб |
| `=` | Сбросить масштаб и вписать в окно |
| `/` | Поиск по тексту всего документа (результаты — Telescope/vim.ui.select, переход по странице) |
| `b` | Добавить закладку с необязательным комментарием |
| `B` | Список закладок (Telescope) |
| `t` | Оглавление документа (Telescope) |
| `d` | Переключить тёмный/обычный режим |
| `q` | Закрыть просмотрщик |
| `z` / `e` | Совместимые клавиши upstream pdfreader: zoom in / reset |

Позиция чтения, режим просмотра и закладки сохраняются в `~/.local/share/nvim/pdfreader/data/data.json` (state pdfreader; в тестах использовался изолированный XDG-каталог). Восстановление позиции и закладок после перезапуска исправлено нашим патчем `State.load` (upstream теряет metatable закладок при загрузке).

Команды PDF:

| Команда | Действие |
| --- | --- |
| `:PdfOpen [file]` | Открыть PDF в текущем окне |
| `:PdfSplit [file]` | Горизонтальный сплит |
| `:PdfVSplit [file]` | Вертикальный сплит |
| `:PdfTab [file]` | Новая вкладка |
| `:PdfNext` / `:PdfPrev` | Следующая / предыдущая страница |
| `:PdfFirst` / `:PdfLast` | Первая / последняя страница |
| `:PdfPage [n]` | Перейти на страницу (без аргумента — запрос) |
| `:PdfZoomIn` / `:PdfZoomOut` / `:PdfZoomReset` | Масштаб / сброс |
| `:PdfFitWidth` / `:PdfFitWindow` | Вписать по ширине / по окну |
| `:PdfDark` / `:PdfLight` | Тёмный / исходные цвета |
| `:PdfText` | Текстовый режим (pdftotext) |
| `:PdfSearch [query]` | Поиск по документу (без аргумента — запрос) |
| `:PdfBookmark [comment]` | Добавить закладку на текущую страницу |
| `:PdfBookmarks` | Список закладок |
| `:PdfToc` | Оглавление |
| `:PdfRecent` | Недавние PDF |
| `:PdfExternal [file]` | Открыть во внешнем просмотрщике |
| `:PdfClose` | Закрыть просмотрщик |

Файлы с пробелами, кириллицей, скобками и кавычками передаются в `vim.system`/`pdftoppm`/`pdftotext`/`pdfinfo` массивами аргументов, без shell. Битые/невалидные PDF показывают read-only сообщение об ошибке с причиной, не перезаписывая файл; `buftype=nowrite`, `swapfile=false`. Внешний просмотрщик — `xdg-open` или `workspace.pdf.external`.

## 8. Просмотр изображений

- Прямое открытие: `:e image.png`, `:ImageOpen path`, перетаскивание из Neo-tree/Oil/Snacks Picker.
- Форматы: PNG, JPEG, JPG, WebP, GIF, SVG, BMP, TIFF/TIF, AVIF (SVG/TIFF/AVIF и др. требуют ImageMagick); также существующие видео-форматы Snacks.
- В буфере изображения: `+` увеличить, `-` уменьшить, `=` вписать в окно, `q` закрыть. Масштаб реализован через `Snacks.image.placement` (хук `workspace/images.lua`, без второго `setup`).
- В Markdown локальные изображения отображаются inline через `snacks.nvim` `doc`; `<Leader>so` на ссылке `![](...)`/`![](path)` открывает вложение в вертикальном сплите.
- Удалённые `http(s)` изображения в Markdown по умолчанию блокируются (`workspace.images.allow_remote = false`), чтобы не скачивать их автоматически.
- Очистка placements выполняется Snacks при `BufWipeout`/`ExitPre` и нашим хуком при закрытии.
- Команды: `:ImageOpen`, `:ImageVSplit`, `:ImageHSplit`, `:ImageTab`, `:ImageExternal`, `:ImageZoomIn`, `:ImageZoomOut`, `:ImageZoomReset`, `:ImageFit`, `:ImageClose`.

## 9. Просмотр документов

`DocumentOpen` автоматически выбирает backend по типу файла:
- PDF → встроенный PDF-ридер;
- изображения → просмотрщик изображений;
- Markdown/HTML/TXT/CSV/JSON/XML/YAML → обычное редактирование Neovim (для Markdown работает render-markdown);
- DOCX/ODT/RTF/EPUB → асинхронная конвертация `pandoc -t gfm` (или текст) в read-only preview-буфер (`buftype=nofile`, `modifiable=false`, `readonly=true`), исходник не изменяется; в preview `q` закрыть, `e` открыть внешне;
- неподдерживаемый тип → предложение открыть системным приложением (`vim.ui.select`), без автоматического запуска.

`DocumentPreview`:
- PDF/изображения → соответствующий просмотрщик;
- HTML → открыть во встроенном браузере (локальный файл, offline для графического);
- Markdown/TXT/CSV/JSON/XML/YAML → read-only просмотр (`:view`, `modifiable=false`) без изменения файла;
- офисные форматы → read-only preview через pandoc.

Команды: `:DocumentOpen [file]`, `:DocumentPreview [file]`, `:DocumentExternal [file]`. Кеш preview: `~/.cache/nvim/workspace/documents` (pandoc), ограничение `cache_files`/`cache_limit_mb`. Макросы/скрипты офисных документов не исполняются; LibreOffice автоматически не запускается.

## 10. Markdown и Obsidian

- `render-markdown.nvim` (уже был установлен) отображает заголовки, таблицы, блоки кода, чекбоксы, callout'ы, ссылки и wiki-ссылки; настройки палитры сохранены.
- `snacks.nvim` image doc включён: локальные изображения в Markdown отображаются inline; математические формулы (`$...$`, `$$...$$`, LaTeX-блоки) рендерятся через `pdflatex` в картинки (при доступном `pdflatex`; `pylatexenc`/`utftex` не требуются). Проверено визуально в kitty.
- `obsidian.nvim`: включён по умолчанию (`optional.obsidian = true`), использует существующий vault (автоопределение `~/Documents/Main/.obsidian`, затем `~/notes`, либо `OBSIDIAN_VAULT`); новый vault не создаётся, существующие заметки не изменяются. `ui.enabled=false` сохраняет текущую монохромную тему/conceallevel. `:Obsidian ...` доступны для backlinks/tags/search и т.п.
- Навигация по ссылкам: `<Leader>so` (normal/visual) вызывает `workspace.documents.open_under_cursor`:
  - Markdown `[text](url)`, `![alt](image)`, HTML/относительные пути, `file://`, вики-ссылки `[[Note]]`, `[[Note#Heading]]`, `[[#Heading]]`, вложения `![[file.pdf]]`;
  - URL → встроенный браузер в вертикальном сплите;
  - PDF → PDF-ридер в вертикальном сплите;
  - изображение/офисный документ → сплит (изображение/read-only preview);
  - Markdown-заметка → открытие в текущем окне (поиск по vault при короткой wiki-ссылке), переход к заголовку `#...`;
  - отсутствующий файл/ссылка → уведомление, заметки не создаются.
- `<Leader>su` открывает URL под курсором/в выделении в браузере.

## 11. Математика и LaTeX

- Используются существующие TeX Live (`pdflatex`, `xelatex`, `lualatex`, `bibtex`), `vimtex`, `texlab`; shell escape не включается.
- Установлен пользовательский `latexmk` (скрипт + `sigtrap.pm`) в `~/.local/bin`/`~/.local/share/latexmk`, чтобы VimTeX использовал надёжную многопроходную сборку; при отсутствии `latexmk` конфигурация автоматически переключается на валидный `generic` с `pdflatex` (исправлена исходная ошибка метода `pdflatex`, которого нет в VimTeX).
- Проводник PDF: `g:vimtex_view_method = "workspace"` — `:VimtexView` и `<localleader>lv` открывают/обновляют PDF во встроенном ридере (вертикальный сплит при первом открытии), без внешнего приложения. `g:vimtex_view_automatic` зависит от `workspace.latex.auto_preview` (по умолчанию 1).
- Событие `User VimtexEventCompileSuccess` (и штатный callback VimTeX) вызывают `workspace.latex.on_compile_success`: PDF перерисовывается на текущей странице (позиция чтения сохраняется); если открыт `LatexWorkspace` с placeholder, PDF подставляется в зарезервированное окно.
- `:LatexWorkspace [file.tex]` создаёт новую вкладку: TeX-исходник слева, скомпилированный PDF (или placeholder с инструкцией) справа, фокус остаётся в исходнике. Если PDF ещё не собран, запустите `:VimtexCompile` / `:VimtexCompileSS` (или `<localleader>ll`); после успешной сборки PDF появится/обновится автоматически.
- Ошибки компиляции: VimTeX заполняет quickfix; используйте `:copen`, `:lopen`, существующее отображение `<Leader>xq` (quickfix) и навигацию `:cnext`/`:cprevious`; `vim.g.vimtex_quickfix_mode = 0` сохранён.
- Ограничения: интегрированный просмотрщик не выполняет synctex-переход к точной строке/странице (утилита `synctex` отсутствует в системе, а `_start` адаптера открывает/обновляет PDF без разбора `.synctex.gz`); обратный поиск (клик в PDF → строка TeX) недоступен. Внешний просмотрщик можно использовать через `workspace.latex`/ручное `:DocumentExternal`, если нужен synctex вне Neovim.

## 12. Полная таблица команд

| Команда | Назначение |
| --- | --- |
| `:Browser [url\|file]` | Открыть URL/файл во встроенном браузере (backend по умолчанию) |
| `:BrowserSplit [url\|file]` | Браузер в горизонтальном сплите |
| `:BrowserVSplit [url\|file]` | Браузер в вертикальном сплите |
| `:BrowserTab [url\|file]` | Браузер в новой вкладке |
| `:BrowserText [url\|file]` | Текстовый браузер (lynx/w3m/elinks) |
| `:BrowserGUI [url\|file]` | Графический браузер shoji |
| `:BrowserExternal [url\|file]` | Внешний браузер |
| `:BrowserSearch [query]` | Поиск в интернете |
| `:BrowserOpenUnderCursor` | Открыть URL под курсором/выделением |
| `:BrowserLocalhost [port]` | Открыть localhost (по умолчанию 3000) |
| `:BrowserReload` | Перезагрузить страницу |
| `:BrowserBack` / `:BrowserForward` | Назад / вперёд |
| `:BrowserClose` | Закрыть браузер |
| `:PdfOpen [file]` | Открыть PDF |
| `:PdfSplit [file]` | PDF в горизонтальном сплите |
| `:PdfVSplit [file]` | PDF в вертикальном сплите |
| `:PdfTab [file]` | PDF в новой вкладке |
| `:PdfNext` / `:PdfPrev` | Следующая / предыдущая страница |
| `:PdfFirst` / `:PdfLast` | Первая / последняя страница |
| `:PdfPage [n]` | Перейти на страницу |
| `:PdfZoomIn` / `:PdfZoomOut` / `:PdfZoomReset` | Масштаб / сброс |
| `:PdfFitWidth` / `:PdfFitWindow` | Вписать по ширине / окну |
| `:PdfDark` | Тёмный режим |
| `:PdfLight` | Исходные цвета |
| `:PdfText` | Текстовый режим |
| `:PdfSearch [query]` | Поиск по PDF |
| `:PdfBookmark [comment]` | Добавить закладку |
| `:PdfBookmarks` | Закладки |
| `:PdfToc` | Оглавление |
| `:PdfRecent` | Недавние PDF |
| `:PdfExternal [file]` | Внешний PDF-просмотрщик |
| `:PdfClose` | Закрыть PDF |
| `:DocumentOpen [file]` | Открыть документ подходящим способом |
| `:DocumentPreview [file]` | Read-only предпросмотр / браузер для HTML |
| `:DocumentExternal [file]` | Открыть системным приложением |
| `:ImageOpen [file]` | Открыть изображение |
| `:ImageVSplit` / `:ImageHSplit` / `:ImageTab` | Открыть изображение в сплите/вкладке |
| `:ImageExternal [file]` | Внешний просмотрщик изображений |
| `:ImageZoomIn` / `:ImageZoomOut` / `:ImageZoomReset` / `:ImageFit` | Масштаб / вписать |
| `:ImageClose` | Закрыть изображение |
| `:StudyWorkspace [notes] [pdf]` | Новая вкладка: заметки слева, PDF справа |
| `:ResearchWorkspace [notes] [url]` | Новая вкладка: заметки слева, браузер справа |
| `:DevWorkspace [source] [url]` | Новая вкладка: исходник, браузер, терминал |
| `:LatexWorkspace [tex]` | Новая вкладка: TeX слева, PDF/placeholder справа |
| `:checkhealth workspace` | Диагностика всего расширения |
| `:PDFReader ...` | Существующие подкоманды pdfreader сохранены (`setViewMode`, `setPage`, `addBookmark`, `showBookmarks`, `showRecentBooks`, `showToc`, `saveState`, `clearState`, `redrawPage`, `setAutosave`) |
| `:Obsidian ...` | Команды плагина Obsidian |
| `:VimtexCompile`, `:VimtexCompileSS`, `:VimtexView`, `:VimtexStop` | Существующие команды VimTeX |

Дополнение файлов реализовано для `:Pdf*`, `:Document*`, `:Image*`, `:Browser*` (недавние URL + файлы) и команд рабочих пространств.

## 13. Полная таблица горячих клавиш

Глобальный префикс `<Leader>s` (Space → s) выбран потому, что ранее не использовался; существующие отображения не перезаписаны. Значения смотрите в `:map <Space>s` / `:WhichKey`.

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `Space s b` | n | Открыть браузер (backend по умолчанию) |
| `Space s g` | n | Графический браузер shoji |
| `Space s t` | n | Текстовый браузер |
| `Space s s` | n | Поиск в интернете |
| `Space s u` | n, x | Открыть URL под курсором/в выделении |
| `Space s v` | n | Браузер в вертикальном сплите |
| `Space s h` | n | Браузер в горизонтальном сплите |
| `Space s n` | n | Браузер в новой вкладке |
| `Space s l` | n | Открыть localhost:3000 |
| `Space s e` | n | Открыть во внешнем браузере |
| `Space s r` | n | Перезагрузить страницу |
| `Space s [` / `Space s ]` | n | Назад / вперёд |
| `Space s x` | n | Закрыть браузер |
| `Space s p o` | n | Открыть PDF |
| `Space s p v` | n | PDF в вертикальном сплите |
| `Space s p h` | n | PDF в горизонтальном сплите |
| `Space s p t` | n | PDF в новой вкладке |
| `Space s p r` | n | Недавние PDF |
| `Space s p b` | n | Закладки PDF |
| `Space s p c` | n | Оглавление PDF |
| `Space s p s` | n | Поиск по PDF |
| `Space s p d` | n | Переключить тёмный режим PDF |
| `Space s p e` | n | Открыть PDF внешне |
| `Space s p q` | n | Закрыть PDF |
| `Space s d o` | n | Открыть документ |
| `Space s d p` | n | Предпросмотр документа |
| `Space s d e` | n | Открыть документ внешне |
| `Space s o` | n, x | Открыть ссылку/вложение под курсором/в выделении |
| `Space s i o` | n | Открыть изображение |
| `Space s i v` | n | Изображение в вертикальном сплите |
| `Space s i h` | n | Изображение в горизонтальном сплите |
| `Space s i t` | n | Изображение в новой вкладке |
| `Space s i e` | n | Изображение внешне |
| `Space s w s` | n | StudyWorkspace (заметки + PDF) |
| `Space s w r` | n | ResearchWorkspace (заметки + браузер) |
| `Space s w d` | n | DevWorkspace (код + браузер + терминал) |
| `Space s w l` | n | LatexWorkspace (TeX + PDF) |

Buffer-local клавиши PDF: `j`, `k`, `h`, `l`, `n`, `p`, `gg`, `G`, `+`, `-`, `=`, `/`, `b`, `B`, `t`, `d`, `q` (см. раздел 7).
Buffer-local клавиши изображения: `+`, `-`, `=`, `q`.
Текстовый браузер: normal mode `q`, `i`, `Enter`, `r`, `h`/`←`, `l`/`→`, `/`; выход из terminal mode — `Ctrl-\ Ctrl-n`.
Shoji: `j`/`k`, `Ctrl-d`/`Ctrl-u`, `gg`/`G`, `b`/`f`, `r`, `o`, `i`, `q`, `Esc` для выхода из поля ввода.
Preview-буфер офисного документа: `q` закрыть, `e` открыть внешне.

## 14. Рабочие пространства

Все команды создают новую вкладку (`:tabnew`), не закрывая существующие вкладки/окна и не сбрасывая несохранённые буферы. Если файлы не указаны в аргументах, используются существующие picker'ы (`Snacks.picker` / `vim.ui.select`), при отмене выборки новая вкладка не создаётся. Автоматически при запуске Neovim рабочие пространства не активируются.

- `:StudyWorkspace [notes.md] [book.pdf]` — заметки/код в левом окне, PDF в правом; параметры `workspace.layouts.split_direction` (`vertical`/`horizontal`) и `split_ratio` (доля первого окна) применяются.
- `:ResearchWorkspace [notes.md] [url]` — заметки слева, браузер справа; URL запрашивается, если не передан; backend браузера по умолчанию.
- `:DevWorkspace [source] [url]` — исходник и браузер в верхней строке, нативный terminal-буфер с shell внизу (`workspace.layouts.terminal_height`, по умолчанию 12); терминальный процесс останавливается при очистке буфера (`BufWipeout`); для остановки shell также работает обычное закрытие окна/буфера.
- `:LatexWorkspace [file.tex]` — TeX слева, PDF справа; если PDF отсутствует — placeholder с целью `/path/file.pdf`; после успешной компиляции VimTeX PDF подставляется в это окно; если PDF уже есть — открывается сразу.

Закрытие вкладок/окон — обычными средствами Neovim (`:tabclose`, `:q`, `Space q`/`Space Q`).

## 15. Параметры конфигурации

Defaults находятся в `lua/core/profiles.lua` (секция `workspace`), переопределяются через `lua/local.lua` (файл игнорируется Git; пример — `lua/local.lua.example`):

```lua
return {
  workspace = {
    browser = {
      enabled = true,
      backend = "auto",              -- auto | text | graphical | external
      text_browser = "auto",         -- auto | w3m | lynx | elinks
      search_engine = "duckduckgo",  -- duckduckgo | google | startpage | wikipedia | yandex
      search_url = nil,              -- свой URL-префикс; %s заменяется на query
      home = "https://duckduckgo.com/",
      external = "xdg-open",
      graphical = {
        enabled = true,
        shoji_bin = "shoji",
        docker = "docker",
        container_image = "shoji:0.4.0",
      },
    },
    pdf = {
      enabled = true,
      dark_mode = false,
      render_quality = 150,          -- DPI pdftoppm
      cache_pages = 200,
      cache_limit_mb = 256,
      remember_position = true,
      external = "xdg-open",
    },
    images = {
      enabled = true,
      allow_remote = false,          -- remote Markdown images blocked by default
      external = "xdg-open",
    },
    documents = {
      enabled = true,
      directory = vim.fn.expand "~/Documents",
      cache_files = 100,
      cache_limit_mb = 32,
      external = "xdg-open",
    },
    latex = {
      enabled = true,
      auto_preview = true,
    },
    layouts = {
      enabled = true,
      split_direction = "vertical",  -- vertical | horizontal
      split_ratio = 0.5,             -- доля первого окна
      terminal_height = 12,
      dev_url = "http://127.0.0.1:3000",
    },
  },
  optional = { obsidian = true },
}
```

Также действуют существующие переменные и настройки: `NVIM_PROFILE`, `NVIM_ASCII`, `NVIM_NO_RESTORE`, `OBSIDIAN_VAULT`, `LAZY`, `features.markdown`, `features.latex`.

## 16. Производительность

- Новые тяжёлые интеграции не загружаются при старте Neovim: `shoji` — только при первом графическом открытии; `pdfreader.nvim` — по событию PDF-файла; `obsidian.nvim` — `ft=markdown`; `snacks` doc/image — по `FileType`/`BufReadCmd`.
- При старте загружаются только небольшие Lua-модули `lua/workspace/*` (замер: ~3–4 мс в `polish.lua`).
- Замер старта (headless, реальная конфигурация, без сессии): до изменений 109–128 мс (медиана ~122 мс), после изменений 10 запусков: min 106.7 мс, медиана 110.9 мс, max 140.5 мс — регрессии нет; вариативность связана с системой/кэшем.
- PDF: рендерится только одна страница по требованию, асинхронно (`vim.system` + callback), без синхронного `magick` на основной странице; кеш ограничен (200 файлов/256 МБ), старые файлы удаляются; страницы не рендерятся заранее.
- Изображения: conversion Snacks кеширует в `~/.cache/nvim/snacks/image`; наши модули не создают таймеров/поллинга.
- Браузер: графический контейнер запускается только по запросу, завершается при закрытии буфера/выходе Neovim; текстовый процесс завершается вместе с буфером; нет фоновых сервисов.
- LaTeX: `latexmk`/VimTeX запускаются только по команде компиляции (`auto_preview` управляет только открытием/обновлением PDF после успешной сборки).
- Документы: pandoc-конвертация асинхронная, кеш ограничен 100 файлами/32 МБ.
- Существующие оптимизации (lazy-load, large file thresholds, Focus/Zen, отключение форматирования больших файлов) не изменялись.

## 17. Известные ограничения

- **shoji** — ранний экспериментальный прототип: нет вкладок браузера, контекстного меню, загрузок, WebGL/видео; не поддерживается tmux; внутри контейнера отключён внутренний sandbox WebKit (изоляция — контейнер); `shoji ctl --name` недоступен из хоста; кадры идут inline, а не через временные файлы; upstream-тест `embed_test.py` проходит по рендерингу/вводу/прокрутке/закрытию, но ожидаемо не проходит проверки ctl через границу контейнера и temp-file frames.
- Графический браузер требует kitty/Ghostty и Docker-образа; в других терминалах `:Browser` автоматически использует текстовый браузер, `:BrowserGUI` сообщает причину и делает fallback.
- `w3m` не установлен (нет прав на системные пакеты); используется существующий `lynx`. При появлении `w3m` в PATH он выбирается первым. `BrowserForward` в lynx отправляет Right arrow, что в зависимости от состояния страницы может следовать по ссылке; полноценная история доступна внутри lynx (клавиша Delete — список истории).
- PDF: тёмный режим требует ImageMagick (`magick`) для постобработки; попутное создание cover для закладок в pdfreader выполняется синхронно (редкое действие); поиск по PDF ограничен 500 совпадениями и требует `pdftotext`; fit-to-width показывает страницу шире окна с вертикальной прокруткой.
- Интегрированный LaTeX-просмотрщик не делает synctex-переход к строке и не поддерживает inverse search (в системе нет `synctex`; внешний просмотрщик с synctex можно использовать через `:DocumentExternal`).
- Markdown-математика рендерится Snacks через `pdflatex`; при отсутствии `pdflatex` формулы не отображаются как изображения (исходный LaTeX остаётся текстом). `render-markdown` unicode-рендер LaTeX не включён, так как нет `pylatexenc`/`utftex`.
- Obsidian UI-эффекты отключены намеренно (`ui.enabled=false`), чтобы не менять текущую палитру/свёртку; используются навигация/ссылки/backlinks/команды плагина. Obsidian watcher может работать в фоне при открытом markdown (свойство плагина; отключается `overrides.file.watch=false` в настройках плагина).
- Офисные preview: только pandoc-конвертация в GFM/текст; формулы DOCX могут терять часть оформления; PDF/XLSX/PPTX не конвертируются; LibreOffice не используется автоматически.
- Внешние приложения (`xdg-open`, внешний браузер/просмотрщик) не проверялись реальным запуском в headless-тестах; проверена только команда и наличие `xdg-open`.
- Графический рендеринг проверен в kitty под тестовым Weston (headless Wayland с pixman), а не на физическом дисплее пользователя; на реальном рабочем столе возможны отличия масштабирования/DPI.

## 18. Устранение неисправностей

- Запустите `:checkhealth workspace` и `:ConfigHealth`; посмотрите предупреждения (headless-сессия, TERM без kitty, отсутствие tmux-поддержки и т.п. — ожидаемы в соответствующих окружениях).
- **PDF пустой / бинарный текст**: проверьте `TERM` (в kitty должен быть `xterm-kitty`), наличие `pdftoppm`, `pdftotext`, `pdfinfo`, `magick`; при неподдерживаемом терминале pdfreader автоматически переходит в текстовый режим. Для проверки: `:PdfText`, затем `:PdfLight`. Ошибка «Cannot open PDF» означает невалидный файл/заголовок `%PDF-`.
- **PDF графический режим не появляется**: проверьте `:checkhealth workspace`; возможно, терминал не kitty/Ghostty или Snacks не подтвердил graphics; смотрите `:messages` и `:checkhealth snacks`.
- **Shoji не открывается**: `:checkhealth workspace` (launcher `~/.local/bin/shoji`, Docker образ `shoji:0.4.0`, `nvim_ui_send`, kitty/ghostty). Пересоберите образ: `docker build -t shoji:0.4.0 scripts/shoji-container` (нужен интернет для скачивания релиза/пакетов). Проверьте `docker run --rm shoji:0.4.0 --help`. Если образ отсутствует, `:BrowserGUI` сообщит и откроет текстовый браузер.
- **Текстовый браузер не стартует**: проверьте `which lynx` (или `w3m`/`elinks`) и `:checkhealth workspace`; `:BrowserText`.
- **Локальный HTML в shoji не загружается**: проверьте путь (должен существовать), для файлов в `$HOME` в контейнер копируется только сам файл (соседние ресурсы могут быть недоступны — перенесите страницу в отдельный каталог); для локального файла сеть отключена намеренно.
- **Markdown-изображение не показано**: локальный путь должен существовать; удалённые URL блокируются по умолчанию — включите `workspace.images.allow_remote = true`, если действительно нужно; для SVG/TIFF/AVIF проверьте `magick`.
- **DOCX/ODT/RTF/EPUB пустой preview**: проверьте `pandoc --version`; причина ошибки выводится в read-only буфере и уведомлении; исходник не изменяется; `:DocumentExternal` для системного приложения.
- **LaTeX**: если `:VimtexCompile` не работает, проверьте `:checkhealth workspace` (TeX engine, latexmk, VimTeX), `:messages`; при отсутствии `latexmk` сработает `generic` + `pdflatex`. Ошибки — `:copen`/`<Leader>xq`. Если PDF не обновился, проверьте `:VimtexView` и путь из `workspace.latex.output_pdf`.
- **Закладки/позиция PDF не восстанавливаются**: проверьте права на `~/.local/share/nvim/pdfreader/data/data.json` и `workspace.pdf.remember_position`; состояние сохраняется при перелистывании/уходе с буфера/выходе.
- **Шрифты/иконки**: `NVIM_ASCII=1` для ASCII-иконок; существующая палитра не менялась.

## 19. Проверки здоровья

- `:checkhealth workspace` — полная диагностика: Neovim/UI/`nvim_ui_send`, терминал, текстовый/графический браузер, Docker-образ, инструменты PDF/изображений/документов, плагины, Obsidian vault, TeX, VimTeX, права кеша/состояния, augroup'ы, команды.
- `:ConfigHealth` — прежняя проверка конфигурации (профиль, языки, SDK, фичи, бэкапы).
- `:checkhealth snacks` — проверка Kitty Graphics Protocol/placeholder'ов, `magick`, `gs`, LaTeX-парсера Snacks.
- `:checkhealth vim.lsp` — LSP.

Ожидаемые предупреждения: в headless/не-kitty сессии — про терминал/графику; про sandbox WebKit в контейнере — документированное ограничение upstream; отсутствие `tectonic` — используется `pdflatex`.

## 20. Резервные копии

Перед изменениями создана полная резервная копия рабочего дерева конфигурации (включая неотслеживаемые локальные файлы, без `.git`), а также сохранены `lazy-lock.json`, `git status`/`git diff`:

```
/home/michael/.local/state/nvim/workspace-backups/20261227-201106/
├── config/                 # копия /home/michael/.config/nvim до изменений
├── lazy-lock.json          # исходный lock-файл
├── git-status.txt
├── git-diff.patch
├── git-diff-stat.txt
└── manifest.txt            # созданные/изменённые файлы, установленные артефакты
```

Символическая ссылка `latest` указывает на этот каталог: `/home/michael/.local/state/nvim/workspace-backups/latest`. Существующие архивы `:ConfigBackup` в `~/.local/state/nvim/config-backups/` не изменялись и не удалялись.

## 21. Точная процедура отката

Откат затрагивает только созданное этой задачей. Не используйте `git reset --hard`/`git clean -fd`/удаление всего каталога конфигурации.

```bash
B=/home/michael/.local/state/nvim/workspace-backups/20261227-201106

# 1. Восстановить изменённые существующие файлы из резервной копии
cp -a "$B/config/lua/core/profiles.lua"        ~/.config/nvim/lua/core/profiles.lua
cp -a "$B/config/lua/plugins/interface.lua"    ~/.config/nvim/lua/plugins/interface.lua
cp -a "$B/config/lua/plugins/tools.lua"        ~/.config/nvim/lua/plugins/tools.lua
cp -a "$B/config/lua/plugins/editor.lua"       ~/.config/nvim/lua/plugins/editor.lua
cp -a "$B/config/lua/plugins/shortcuts.lua"    ~/.config/nvim/lua/plugins/shortcuts.lua
cp -a "$B/config/lua/polish.lua"               ~/.config/nvim/lua/polish.lua
cp -a "$B/config/lazy-lock.json"               ~/.config/nvim/lazy-lock.json
cp -a "$B/config/README.md"                    ~/.config/nvim/README.md
cp -a "$B/config/KEYMAPS.md"                   ~/.config/nvim/KEYMAPS.md

# 2. Удалить только созданные файлы конфигурации
rm -f  ~/.config/nvim/lua/plugins/browser.lua \
       ~/.config/nvim/lua/plugins/pdf.lua \
       ~/.config/nvim/lua/plugins/workspace.lua \
       ~/.config/nvim/autoload/vimtex/view/workspace.vim \
       ~/.config/nvim/docs/nvim-workspace.md \
       ~/.config/nvim/scripts/shoji-container/Dockerfile \
       ~/.config/nvim/scripts/shoji-launcher.sh
rmdir  ~/.config/nvim/scripts/shoji-container ~/.config/nvim/autoload/vimtex/view 2>/dev/null || true
rm -rf ~/.config/nvim/lua/workspace

# 3. Удалить пользовательские артефакты, установленные задачей
rm -f  ~/.local/bin/shoji ~/.local/bin/latexmk
rm -rf ~/.local/share/latexmk
docker rmi shoji:0.4.0 2>/dev/null || true

# 4. Удалить установленные этой задачей плагины (их не было до задачи)
rm -rf ~/.local/share/nvim/lazy/shoji \
       ~/.local/share/nvim/lazy/pdfreader.nvim \
       ~/.local/share/nvim/lazy/obsidian.nvim

# 5. При желании удалить только созданные кеши/состояние расширения
#    (не трогать существующие данные других плагинов/сессий!)
rm -rf ~/.cache/nvim/workspace ~/.local/state/nvim/workspace
```

После отката перезапустите Neovim и проверьте `:ConfigHealth`/`:checkhealth`. Если вы использовали `:Lazy update` после задачи — восстановите плагины по исходному `lazy-lock.json` через `:Lazy restore`. Резервная копия `$B` остаётся на месте; при необходимости можно дополнительно запустить существующий `:ConfigRestore`.

## 22. Как отключить отдельные компоненты

Через `lua/local.lua` (перезапустить Neovim; значения deep-merge с defaults):

```lua
return {
  workspace = {
    browser = {
      enabled = false,             -- убрать команды/клавиши браузера; плагин shoji отключится
      graphical = { enabled = false }, -- отключить только графический shoji, оставив текстовый
    },
    pdf = { enabled = false },       -- отключить PDF-команды и lazy-плагин pdfreader
    documents = { enabled = false }, -- отключить DocumentOpen/DocumentPreview/DocumentExternal
    images = { enabled = false },    -- отключить image viewer/команды и inline-изображения Snacks
    latex = { enabled = false, auto_preview = false }, -- LatexWorkspace/авто-просмотр
    layouts = { enabled = false },   -- отключить команды рабочих пространств
  },
  optional = { obsidian = false },   -- отключить obsidian.nvim
  features = {
    markdown = false,                -- отключить render-markdown/markdown-preview/Snacks doc
    latex = false,                   -- отключить VimTeX/TexLab
  },
}
```

- Только текстовый браузер: `workspace.browser.backend = "text"`.
- Только внешний браузер: `workspace.browser.backend = "external"`.
- Отключить скачивание удалённых изображений (уже по умолчанию): `workspace.images.allow_remote = false`.
- Отключить сохранение позиции PDF: `workspace.pdf.remember_position = false`.
- Отключить автопоказ PDF после сборки LaTeX: `workspace.latex.auto_preview = false`.
- Полное удаление расширения — процедура отката в разделе 21. Отдельный компонент можно также отключить, удалив соответствующий lazy-плагин/модуль из конфигурации (см. manifest).

## 23. Безопасное обновление интеграций

- Перед обновлением конфигурации/плагинов создайте архив: `:ConfigBackup` (существующий механизм, `~/.local/state/nvim/config-backups/`).
- Не запускайте `:Lazy update` целиком без резервной копии; обновляйте точечно: `:Lazy update pdfreader.nvim shoji obsidian.nvim` (или закрепите нужные commit'ы/теги и выполните `:Lazy restore`). После обновления сверьте `lazy-lock.json` и выполните `:checkhealth workspace`, затем тесты PDF/браузера/Markdown.
- `pdfreader.nvim`: наша интеграция опирается на внутренние модули `pdfreader.utils/state/book/commands`; после обновления плагина проверьте, что `lua/workspace/pdf.lua` (`M.configure`) по-прежнему находит эти API, и запустите headless-проверку открытия PDF/закладок/поиска. Исходники upstream в `lazy/pdfreader.nvim` не патчить — правки вносить в `lua/workspace/pdf.lua`.
- `shoji`: обновление версии требует обновления `SHOJI_VERSION`/`SHOJI_SHA256` в `scripts/shoji-container/Dockerfile`, пересборки `docker build -t shoji:0.4.0 scripts/shoji-container` и обновления `workspace.browser.graphical.container_image`/launcher при необходимости; проверьте `embed`-совместимость и визуально откройте тестовую HTML-страницу.
- `snacks.nvim`: image doc API и `placement` могут меняться между версиями (сейчас закреплён commit в `lazy-lock.json`); после обновления проверьте `:checkhealth snacks`, inline-изображения Markdown и PDF-рендер.
- `obsidian.nvim`: после обновления проверьте загрузку на существующем vault (`:checkhealth workspace`, `:Obsidian check`), не запускайте миграции/команды, изменяющие заметки, без необходимости; UI остаётся `ui.enabled=false`.
- `latexmk`/`sigtrap.pm` установлены пользовательскими файлами без пакетного менеджера; при обновлении замените файлы в `~/.local/share/latexmk` и проверьте `latexmk -v`; при отсутствии `latexmk` автоматически используется `generic` + `pdflatex`.
- Системные пакеты (TeX Live, Poppler, ImageMagick, pandoc, kitty, Docker) не обновлялись в рамках задачи; обновляйте их обычными средствами дистрибутива с пониманием влияния на соответствующие инструменты.
