local M = {}

local function executable(name) return vim.fn.executable(name) == 1 end

local function check(label, ok, detail)
  return {
    ok = ok,
    label = label,
    detail = detail or "",
  }
end

local function version_line(cmd, label)
  if not executable(cmd) then return check(label, false, "не найдено") end
  local result = vim.system({ cmd, "--version" }, { text = true }):wait()
  local line = result.code == 0 and (result.stdout or ""):match "[^\r\n]+" or "установлено"
  return check(label, true, line)
end

local function sdk_check(label, path)
  return check(label, vim.uv.fs_stat(path) ~= nil, path)
end

function M.items()
  local cfg = require "config"
  local toolchains = require "core.toolchains"
  local items = {}

  items[#items + 1] = {
    title = "Ядро",
    entries = {
      check("Neovim", vim.fn.has "nvim-0.12" == 1, vim.version and tostring(vim.version()) or "версия неизвестна"),
      check("Профиль", true, cfg.profile),
      check("Каталог конфигурации", true, vim.fn.stdpath "config"),
      check("Git", executable "git", executable "git" and "доступен" or "не найден"),
      check("curl", executable "curl", executable "curl" and "доступен" or "не найден"),
      check("tar", executable "tar", executable "tar" and "доступен" or "не найден"),
      check("Компилятор C", executable "cc" or executable "gcc" or executable "clang", "cc/gcc/clang"),
      check("ripgrep", executable "rg", executable "rg" and "доступен" or "не найден"),
      check("Node.js", executable "node", executable "node" and "доступен" or "не найден"),
      check("npm", executable "npm", executable "npm" and "доступен" or "не найден"),
      check("Python", executable "python3" or executable "python", executable "python3" and "python3" or "python"),
    },
  }

  local languages = {}
  languages[#languages + 1] = version_line("python3", "Python")
  if not executable "python3" then languages[#languages] = version_line("python", "Python") end
  languages[#languages + 1] = check("Rust", executable "cargo" and executable "rustc", "cargo/rustc")
  languages[#languages + 1] = check("Go", executable "go", "go")
  languages[#languages + 1] = check("Java", executable "javac" and executable "java", "javac/java")
  languages[#languages + 1] = check("C# / .NET", executable "dotnet", "dotnet")
  languages[#languages + 1] = check("LaTeX (pdflatex)", executable "pdflatex", "pdflatex")
  languages[#languages + 1] = check("SQL клиенты", executable "sqlite3" or executable "psql" or executable "mysql", "sqlite3/psql/mysql")
  items[#items + 1] = { title = "Языки и компиляторы", entries = languages }

  local sdk = vim.fn.stdpath "data" .. "/sdk"
  items[#items + 1] = {
    title = "Локальные SDK",
    entries = {
      sdk_check("SDK bin", sdk .. "/bin"),
      sdk_check("Node SDK", sdk .. "/node/node_modules/.bin"),
      sdk_check("JDK", sdk .. "/jdk/bin/javac"),
      sdk_check(".NET SDK", sdk .. "/dotnet/dotnet"),
      sdk_check("JDT LS", sdk .. "/jdtls/bin/jdtls"),
      sdk_check("LaTeX libcrypt", sdk .. "/latexindent/lib/libcrypt.so.1"),
      check("Локальный JDT LS", toolchains.local_jdtls),
    },
  }

  local features = {}
  for _, name in ipairs { "debugging", "testing", "http", "database", "markdown", "latex", "rust" } do
    features[#features + 1] = check(name, cfg.features[name] == true, cfg.features[name] and "включено" or "выключено")
  end
  for _, name in ipairs { "rainbow_delimiters", "smooth_scroll", "current_scope", "auto_resize_windows" } do
    features[#features + 1] = check("UI: " .. name, cfg.ui[name] == true, cfg.ui[name] and "включено" or "выключено")
  end
  features[#features + 1] = check("Discord presence", cfg.features.discord == true, cfg.features.discord and "включено" or "выключено")
  items[#items + 1] = { title = "Возможности", entries = features }

  local backups = require "workbench.backup".list()
  items[#items + 1] = {
    title = "Обслуживание",
    entries = {
      check("Резервные копии", #backups > 0, #backups .. " архив(ов)"),
      check("KEYMAPS.md", vim.uv.fs_stat(vim.fn.stdpath "config" .. "/KEYMAPS.md") ~= nil, "справочник клавиш"),
      check("lazy-lock.json", vim.uv.fs_stat(vim.fn.stdpath "config" .. "/lazy-lock.json") ~= nil, "зафиксированные версии"),
      check("Локальные настройки", vim.uv.fs_stat(vim.fn.stdpath "config" .. "/lua/local.lua") ~= nil, "lua/local.lua"),
    },
  }

  return items
end

function M.lines()
  local cfg = require "config"
  local lines = {
    "# Проверка конфигурации Neovim",
    "",
    "Профиль: `" .. cfg.profile .. "`",
    "Дата: " .. os.date "%Y-%m-%d %H:%M:%S",
    "",
  }
  local missing = 0
  for _, section in ipairs(M.items()) do
    lines[#lines + 1] = "## " .. section.title
    lines[#lines + 1] = ""
    for _, entry in ipairs(section.entries) do
      local mark = entry.ok and "✓" or "!"
      if not entry.ok then missing = missing + 1 end
      local detail = entry.detail ~= "" and (" — " .. entry.detail) or ""
      lines[#lines + 1] = string.format("- %s **%s**%s", mark, entry.label, detail)
    end
    lines[#lines + 1] = ""
  end
  lines[#lines + 1] = missing == 0 and "**Все проверки пройдены.**" or ("**Предупреждений:** " .. missing)
  return lines
end

function M.open()
  local lines = M.lines()
  vim.cmd "new"
  vim.bo.buftype = "nofile"
  vim.bo.bufhidden = "wipe"
  vim.bo.swapfile = false
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.modifiable = false
  vim.bo.filetype = "markdown"
  vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = 0, silent = true })
  vim.keymap.set("n", "r", function()
    vim.bo.modifiable = true
    vim.api.nvim_buf_set_lines(0, 0, -1, false, M.lines())
    vim.bo.modifiable = false
  end, { buffer = 0, silent = true, desc = "Обновить проверку" })
end

function M.setup()
  vim.api.nvim_create_user_command("ConfigHealth", function() M.open() end, { desc = "Check configuration health" })
  vim.api.nvim_create_user_command("ConfigInfo", function()
    vim.notify(
      string.format(
        "Neovim %s · профиль %s · конфиг %s",
        tostring(vim.version and vim.version() or vim.fn.execute "version"),
        require("config").profile,
        vim.fn.stdpath "config"
      ),
      vim.log.levels.INFO,
      { title = "ConfigInfo" }
    )
  end, { desc = "Show configuration information" })
end

return M
