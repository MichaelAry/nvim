local function jump() require("flash").jump() end
local function run() require("workbench.run").start(false) end
local function pins()
  local harpoon = require "harpoon"
  harpoon.ui:toggle_quick_menu(harpoon:list())
end
local function notify(title, msg)
  vim.notify(msg, vim.log.levels.INFO, { title = title })
end
local function kulala(method)
  local ok, module = pcall(require, "kulala")
  if not ok then return vim.notify("Kulala недоступен или файл не является HTTP-файлом", vim.log.levels.WARN) end
  module[method]()
end
local function coverage_toggle()
  if vim.fn.exists ":CoverageToggle" == 1 then
    vim.cmd "CoverageToggle"
  else
    vim.notify("Покрытие ещё не загружено (требуется :Coverage или данные тестов)", vim.log.levels.INFO)
  end
end
local function toggle_blame()
  local ok, gitsigns = pcall(require, "gitsigns")
  if ok then
    gitsigns.toggle_current_line_blame()
  else
    vim.notify("Gitsigns недоступен в этом буфере", vim.log.levels.INFO)
  end
end
local function markdown_preview()
  if vim.fn.exists ":MarkdownPreviewToggle" == 1 then
    vim.cmd "MarkdownPreviewToggle"
  else
    vim.notify("Откройте Markdown-файл, затем повторите команду", vim.log.levels.INFO)
  end
end

local normal = {
  ["<Leader>j"] = { jump, desc = "Flash jump" },
  ["<Leader>J"] = { function() require("flash").treesitter() end, desc = "Flash syntax selection" },
  ["<Leader>m"] = { desc = "Bookmarks" },
  ["<Leader>ma"] = { function() require("harpoon"):list():add() end, desc = "Pin file" },
  ["<Leader>md"] = { function() require("harpoon"):list():remove() end, desc = "Unpin file" },
  ["<Leader>mm"] = { pins, desc = "Edit pinned files" },
  ["<Leader>yy"] = { function() require("workbench.history").paste() end, desc = "Paste recent yank" },
  ["<Leader>yc"] = { function() require("workbench.history").clear() end, desc = "Clear yank history" },
  ["<Leader>fR"] = { "<Cmd>GrugFar<CR>", desc = "Search and replace in project" },
  ["<Leader>gD"] = { "<Cmd>DiffviewOpen<CR>", desc = "Diff and resolve conflicts" },
  ["<Leader>gH"] = { "<Cmd>DiffviewFileHistory %<CR>", desc = "File history" },
  ["<Leader>gX"] = { "<Cmd>DiffviewClose<CR>", desc = "Close Diffview" },
  ["<Leader>gB"] = { toggle_blame, desc = "Переключить blame текущей строки" },
  ["<Leader>ga"] = { function() require("workbench.git").line_history() end, desc = "История строки или выделения" },
  ["<Leader>gw"] = { function() require("workbench.git").worktrees() end, desc = "Выбрать worktree" },
  ["<Leader>gW"] = { function() require("workbench.git").worktree_add() end, desc = "Создать worktree" },
  ["<Leader>gv"] = { function() require("workbench.git").compare() end, desc = "Сравнить с веткой" },
  ["<Leader>r"] = { desc = "Run and build" },
  ["<Leader>rr"] = { run, desc = "Run current file" },
  ["<Leader>rR"] = { function() require("workbench.build").run_with_args() end, desc = "Запустить с аргументами" },
  ["<F8>"] = { run, desc = "Run current file" },
  ["<S-F8>"] = { function() require("workbench.build").run() end, desc = "Запустить проект" },
  ["<C-F8>"] = { function() require("workbench.run").restart_last() end, desc = "Повторить последнюю задачу" },
  ["<Leader>rb"] = { function() require("workbench.run").start(true) end, desc = "Build or check current file" },
  ["<Leader>rB"] = { function() require("workbench.build").build() end, desc = "Собрать проект" },
  ["<Leader>rA"] = { function() require("workbench.build").start "asan" end, desc = "Собрать с ASan/UBSan" },
  ["<Leader>rk"] = { function() require("workbench.build").clippy() end, desc = "Clippy" },
  ["<Leader>rc"] = { function() require("workbench.build").clean() end, desc = "Очистить результаты сборки" },
  ["<Leader>rs"] = { function() require("workbench.run").stop() end, desc = "Остановить процесс" },
  ["<Leader>rl"] = { function() require("workbench.run").restart_last() end, desc = "Повторить последнюю задачу" },
  ["<Leader>ro"] = { function() require("workbench.run").show_output() end, desc = "Показать последний вывод" },
  ["<Leader>re"] = { function() require("workbench.run").select_env() end, desc = "Выбрать файл окружения" },
  ["<Leader>ri"] = { function() require("workbench.run").select_input() end, desc = "Выбрать файл стандартного ввода" },
  ["<Leader>rw"] = { function() require("workbench.web").start() end, desc = "Предпросмотр веб-страницы" },
  ["<Leader>rm"] = { markdown_preview, desc = "Предпросмотр Markdown" },
  ["<Leader>lo"] = {
    function()
      vim.lsp.buf.code_action {
        apply = true,
        context = { only = { "source.organizeImports" }, diagnostics = {} },
      }
    end,
    desc = "Организовать импорты",
  },
  ["<Leader>lp"] = { function() require("workbench.python").select() end, desc = "Выбрать Python окружение" },
  ["<Leader>rp"] = { "<Cmd>OverseerRun<CR>", desc = "Choose project task" },
  ["<Leader>rt"] = { "<Cmd>OverseerToggle<CR>", desc = "Task list" },
  ["<Leader>ra"] = { "<Cmd>OverseerTaskAction<CR>", desc = "Task actions" },
  ["<Leader>T"] = { desc = "Tests" },
  ["<Leader>Tn"] = { function() require("neotest").run.run() end, desc = "Run nearest test" },
  ["<Leader>Tf"] = { function() require("neotest").run.run(vim.fn.expand "%") end, desc = "Test file" },
  ["<Leader>Ta"] = { function() require("neotest").run.run(vim.fn.getcwd()) end, desc = "Все тесты проекта" },
  ["<Leader>Td"] = { function() require("neotest").run.run { strategy = "dap" } end, desc = "Отладить ближайший тест" },
  ["<Leader>Tl"] = { function() require("neotest").run.run_last() end, desc = "Repeat tests" },
  ["<Leader>Tw"] = { function() require("neotest").watch.toggle(vim.fn.expand "%") end, desc = "Наблюдать за тестами" },
  ["<Leader>Tc"] = { coverage_toggle, desc = "Показать покрытие" },
  ["<Leader>Ts"] = { function() require("neotest").summary.toggle() end, desc = "Test summary" },
  ["<Leader>To"] = { function() require("neotest").output.open { enter = true } end, desc = "Test output" },
  ["<Leader>Tx"] = { function() require("neotest").run.stop() end, desc = "Stop tests" },
  ["<Leader>uT"] = { function() require("treesitter-context").toggle() end, desc = "Toggle code context" },
  ["<Leader>xD"] = { function() require("snacks").picker.diagnostics() end, desc = "Project diagnostics" },
  ["<Leader>xd"] = { function() require("snacks").picker.diagnostics_buffer() end, desc = "Buffer diagnostics" },
  ["<Leader>xt"] = { "<Cmd>Trouble diagnostics toggle<CR>", desc = "Панель проблем" },
  ["<Leader>D"] = { "<Cmd>DBUIToggle<CR>", desc = "База данных" },
  ["<Leader>pB"] = { "<Cmd>ConfigBackup<CR>", desc = "Back up configuration" },
  ["<Leader>pp"] = { "<Cmd>Lazy profile<CR>", desc = "Profile plugin startup" },
  ["<Leader>P"] = { desc = "Проекты" },
  ["<Leader>Pp"] = { function() require("workbench.projects").pick() end, desc = "Выбрать проект" },
  ["<Leader>Pr"] = { function() require("workbench.projects").recent() end, desc = "Недавние проекты" },
  ["<Leader>Pa"] = { function() require("workbench.projects").add_favorite() end, desc = "Добавить в избранное" },
  ["<Leader>Pd"] = { function() require("workbench.projects").remove_favorite() end, desc = "Убрать из избранного" },
  ["<Leader>Ps"] = { function() require("workbench.projects").save_session() end, desc = "Сохранить сессию проекта" },
  ["<Leader>Pc"] = { function() require("workbench.projects").close() end, desc = "Закрыть проект" },
  ["<Leader>Pi"] = { function() notify("Проект", require("workbench.projects").info()) end, desc = "Информация о проекте" },
  ["<Leader>Pt"] = { function() require("workbench.projects").terminal() end, desc = "Терминал проекта" },
  ["<Leader>H"] = { desc = "HTTP" },
  ["<Leader>Hr"] = { function() kulala "run" end, desc = "Выполнить запрос" },
  ["<Leader>Ha"] = { function() kulala "run_all" end, desc = "Выполнить запросы файла" },
  ["<Leader>Hl"] = { function() kulala "replay" end, desc = "Повторить запрос" },
  ["<Leader>He"] = { function() kulala "set_selected_env" end, desc = "Окружение HTTP" },
  ["<Leader>Ho"] = { function() kulala "toggle_view" end, desc = "Заголовки ответа" },
}
for index = 1, 5 do
  normal["<Leader>" .. index] = {
    function() require("harpoon"):list():select(index) end,
    desc = "Jump to pin " .. index,
  }
end

-- Neovim 0.13 supplies native cursors and preserves regular editing commands.
if vim.fn.has "nvim-0.13" == 1 then
  normal["<Leader>mw"] = { "zq*", desc = "Cursors on matching words" }
  normal["<Leader>mn"] = { "zqgn", desc = "Cursors on search matches" }
  normal["<Leader>mc"] = { "<C-L>", desc = "Clear cursors" }
  normal["<Leader>mu"] = { "gQ", desc = "Restore cursors" }
end

return {
  "AstroNvim/astrocore",
  opts = {
    mappings = {
      n = normal,
      x = {
        ["<Leader>j"] = { jump, desc = "Flash jump" },
        ["<Leader>fR"] = {
          function() require("grug-far").open { visualSelectionUsage = "prefill-search" } end,
          desc = "Replace selection in project",
        },
        ["<Leader>ga"] = { function() require("workbench.git").line_history() end, desc = "История выделения" },
      },
    },
  },
}
