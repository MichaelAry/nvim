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
  if not executable(cmd) then return check(label, false, "not found") end
  local result = vim.system({ cmd, "--version" }, { text = true }):wait()
  local line = result.code == 0 and (result.stdout or ""):match "[^\r\n]+" or "installed"
  return check(label, true, line)
end

local function sdk_check(label, path)
  return check(label, vim.uv.fs_stat(path) ~= nil, path)
end

local function tool_check(label, package, command)
  local mason = vim.fn.stdpath "data" .. "/mason/packages/" .. package
  if vim.uv.fs_stat(mason) ~= nil then return check(label, true, "Mason") end
  if executable(command) then return check(label, true, command) end
  return check(label, false, "not installed")
end

function M.items()
  local cfg = require "config"
  local toolchains = require "core.toolchains"
  local items = {}

  items[#items + 1] = {
    title = "Core",
    entries = {
      check("Neovim", vim.fn.has "nvim-0.12" == 1, vim.version and tostring(vim.version()) or "unknown version"),
      check("Profile", true, cfg.profile),
      check("Config directory", true, vim.fn.stdpath "config"),
      check("Git", executable "git", executable "git" and "available" or "not found"),
      check("curl", executable "curl", executable "curl" and "available" or "not found"),
      check("tar", executable "tar", executable "tar" and "available" or "not found"),
      check("C compiler", executable "cc" or executable "gcc" or executable "clang", "cc/gcc/clang"),
      check("ripgrep", executable "rg", executable "rg" and "available" or "not found"),
      check("Node.js", executable "node", executable "node" and "available" or "not found"),
      check("npm", executable "npm", executable "npm" and "available" or "not found"),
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
  languages[#languages + 1] = check("SQL clients", executable "sqlite3" or executable "psql" or executable "mysql", "sqlite3/psql/mysql")
  items[#items + 1] = { title = "Languages and compilers", entries = languages }

  items[#items + 1] = {
    title = "Web development",
    entries = {
      tool_check("TypeScript LS", "typescript-language-server", "typescript-language-server"),
      tool_check("Tailwind CSS LS", "tailwindcss-language-server", "tailwindcss-language-server"),
      tool_check("Emmet LS", "emmet-language-server", "emmet-language-server"),
      tool_check("ESLint LS", "eslint-lsp", "vscode-eslint-language-server"),
      tool_check("Prettier", "prettier", "prettier"),
      tool_check("JS debug adapter", "js-debug-adapter", "js-debug-adapter"),
    },
  }

  local sdk = vim.fn.stdpath "data" .. "/sdk"
  items[#items + 1] = {
    title = "Local SDKs",
    entries = {
      sdk_check("SDK bin", sdk .. "/bin"),
      sdk_check("Node SDK", sdk .. "/node/node_modules/.bin"),
      sdk_check("JDK", sdk .. "/jdk/bin/javac"),
      sdk_check(".NET SDK", sdk .. "/dotnet/dotnet"),
      sdk_check("JDT LS", sdk .. "/jdtls/bin/jdtls"),
      sdk_check("LaTeX libcrypt", sdk .. "/latexindent/lib/libcrypt.so.1"),
      check("Local JDT LS", toolchains.local_jdtls),
    },
  }

  local features = {}
  for _, name in ipairs { "debugging", "testing", "http", "database", "markdown", "latex", "rust" } do
    features[#features + 1] = check(name, cfg.features[name] == true, cfg.features[name] and "enabled" or "disabled")
  end
  for _, name in ipairs { "rainbow_delimiters", "smooth_scroll", "current_scope", "auto_resize_windows" } do
    features[#features + 1] = check("UI: " .. name, cfg.ui[name] == true, cfg.ui[name] and "enabled" or "disabled")
  end
  features[#features + 1] = check("Discord presence", cfg.features.discord == true, cfg.features.discord and "enabled" or "disabled")
  items[#items + 1] = { title = "Features", entries = features }

  local backups = require("workbench.backup").list()
  items[#items + 1] = {
    title = "Maintenance",
    entries = {
      check("Backups", #backups > 0, #backups .. " archive(s)"),
      check("KEYMAPS.md", vim.uv.fs_stat(vim.fn.stdpath "config" .. "/KEYMAPS.md") ~= nil, "keymap reference"),
      check("lazy-lock.json", vim.uv.fs_stat(vim.fn.stdpath "config" .. "/lazy-lock.json") ~= nil, "pinned plugin versions"),
      check("Local settings", vim.uv.fs_stat(vim.fn.stdpath "config" .. "/lua/local.lua") ~= nil, "lua/local.lua"),
    },
  }

  return items
end

function M.lines()
  local cfg = require "config"
  local lines = {
    "# Neovim configuration health check",
    "",
    "Profile: `" .. cfg.profile .. "`",
    "Date: " .. os.date "%Y-%m-%d %H:%M:%S",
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
  lines[#lines + 1] = missing == 0 and "**All checks passed.**" or ("**Warnings:** " .. missing)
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
  end, { buffer = 0, silent = true, desc = "Refresh health check" })
end

function M.setup()
  vim.api.nvim_create_user_command("ConfigHealth", function() M.open() end, { desc = "Check configuration health" })
  vim.api.nvim_create_user_command("ConfigInfo", function()
    vim.notify(
      string.format(
        "Neovim %s · profile %s · config %s",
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
