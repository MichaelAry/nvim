local M = {}

local function warn(text) vim.notify(text, vim.log.levels.WARN, { title = "Run" }) end
local function executable(name) return vim.fn.executable(name) == 1 end
local function is_file(path) local stat = vim.uv.fs_stat(path); return stat and stat.type == "file" end

local function tool(name)
  local dir = vim.fs.root(0, "node_modules")
  local bin = dir and dir .. "/node_modules/.bin/" .. name
  return bin and executable(bin) and bin or name
end

-- Pass argv directly. For compiled programs, chain only a successful build
-- to the executable, escaping each argument separately for the shell.
local function compile(argv, out, build)
  vim.list_extend(argv, { "-o", out })
  if build then return argv end
  return table.concat(vim.tbl_map(vim.fn.shellescape, argv), " ") .. " && " .. vim.fn.shellescape(out)
end

function M.cache(file) return vim.fn.stdpath "cache" .. "/run/" .. vim.fn.sha256(file):sub(1, 16) end

local function file_command(ft, file, dir, build)
  local cache = M.cache(file)
  local bin = cache .. "/program"
  if ft == "c" or ft == "cpp" then
    vim.fn.mkdir(cache, "p")
    local cpp = ft == "cpp"
    return compile(
      { cpp and "c++" or "cc", cpp and "-std=c++20" or "-std=c17", "-Wall", "-Wextra", "-g", file },
      bin,
      build
    )
  elseif ft == "rust" then
    if vim.fs.root(0, "Cargo.toml") then return { "cargo", build and "build" or "run" } end
    vim.fn.mkdir(cache, "p")
    return compile({ "rustc", "--edition=2024", "-g", file }, bin, build)
  elseif ft == "go" then
    local target = vim.fs.root(0, "go.mod") and "." or file
    if not build then return { "go", "run", target } end
    vim.fn.mkdir(cache, "p")
    return { "go", "build", "-o", bin, target }
  elseif ft == "python" then
    local python = require("workbench.python")(dir)
    return build and { python, "-m", "py_compile", file } or { python, file }
  elseif ft == "java" then
    if not build then return { "java", file } end
    vim.fn.mkdir(cache, "p")
    return { "javac", "-g", "-d", cache, file }
  elseif ft == "cs" then
    local project = vim.fs.find(function(name) return name:match "%.csproj$" end, { path = dir, upward = true })[1]
    if build then return { "dotnet", "build", project or file } end
    return { "dotnet", "run", project and "--project" or "--file", project or file }
  elseif ft == "javascript" then
    return build and { "node", "--check", file } or { "node", file }
  elseif ft == "typescript" or ft == "typescriptreact" or ft == "javascriptreact" then
    if not build then return { tool "tsx", file } end
    local root = vim.fs.root(0, "tsconfig.json")
    if root then return { tool "tsc", "--noEmit", "-p", root } end
    return { tool "tsc", "--noEmit", "--allowJs", "--jsx", "react-jsx", file }
  elseif ft == "sh" or ft == "bash" then
    return build and { "bash", "-n", file } or { "bash", file }
  elseif ft == "tex" or ft == "plaintex" then
    return { "pdflatex", "-interaction=nonstopmode", "-synctex=1", file }
  elseif ft == "html" or ft == "css" then
    if build then return { "prettier", "--check", file } end
    local page = ft == "html" and file or dir .. "/index.html"
    if vim.fn.filereadable(page) == 1 then
      vim.ui.open(page)
    else
      warn "Open the HTML entry point first"
    end
    return
  end
  warn "Use :OverseerRun to select a project task"
  return nil
end

function M.command(ft, file, dir, build, opts)
  opts = opts or {}
  local cmd = file_command(ft, file, dir, build)
  if not cmd then return nil end
  local extra = opts.args
  if type(extra) == "string" then extra = vim.split(vim.trim(extra), "%s+", { trimempty = true }) end
  if extra and #extra > 0 then
    if type(cmd) == "table" then
      for _, arg in ipairs(extra) do cmd[#cmd + 1] = arg end
    else
      cmd = cmd .. " " .. table.concat(vim.tbl_map(vim.fn.shellescape, extra), " ")
    end
  end
  return cmd
end

local function input_args()
  local value = vim.fn.input "Аргументы: "
  if value == "" then return nil end
  return vim.split(vim.trim(value), "%s+", { trimempty = true })
end

function M.task(title, cmd, cwd, opts)
  opts = opts or {}
  local env = vim.tbl_extend("force", M._env or {}, opts.env or {})
  if M._stdin then
    if type(cmd) == "table" then
      local escaped = table.concat(vim.tbl_map(vim.fn.shellescape, cmd), " ")
      cmd = { "sh", "-c", escaped .. " < " .. vim.fn.shellescape(M._stdin) }
    else
      cmd = cmd .. " < " .. vim.fn.shellescape(M._stdin)
    end
  end
  local ok, overseer = pcall(require, "overseer")
  if not ok then
    warn "Overseer is not available"
    return nil
  end
  local task = overseer.new_task {
    name = title,
    cmd = cmd,
    cwd = cwd,
    env = env,
  }
  if task:start() then
    M._last_task = task
    if not opts.no_open then task:open_output "horizontal" end
    return task
  end
  warn "Task did not start. See :OverseerInfo"
  return nil
end

function M.run_file(opts)
  opts = opts or {}
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.bo.buftype ~= "" then return warn "Open a source file first" end
  vim.cmd.update()
  local dir = vim.fs.dirname(file)
  local build = opts.build == true
  local cmd = M.command(vim.bo.filetype, file, dir, build, opts)
  if not cmd then return end
  if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 0 then return warn("Missing command: " .. cmd[1]) end
  local title = (build and "Build " or "Run ") .. vim.fs.basename(file)
  return M.task(title, cmd, dir)
end

-- Backward-compatible entry point used by debug and older mappings.
function M.start(build, opts)
  opts = opts or {}
  return M.run_file { build = build == true, args = opts.args }
end

function M.run_with_args()
  local args = input_args()
  if not args then return end
  return M.run_file { build = false, args = args }
end

function M.stop()
  local ok, overseer = pcall(require, "overseer")
  if not ok then return warn "Overseer is not available" end
  local running = {}
  for _, task in ipairs(overseer.list_tasks {}) do
    if task:is_running() or task:is_pending() then running[#running + 1] = task end
  end
  if #running == 0 then return vim.notify("Нет запущенных задач", vim.log.levels.INFO) end
  for _, task in ipairs(running) do task:stop() end
  vim.notify("Остановлено задач: " .. #running, vim.log.levels.INFO)
end

function M.restart_last()
  local ok, overseer = pcall(require, "overseer")
  if not ok then return warn "Overseer is not available" end
  local tasks = overseer.list_tasks {}
  if #tasks == 0 then return vim.notify("Нет задач для повтора", vim.log.levels.INFO) end
  overseer.run_action(tasks[1], "restart")
end

function M.show_output()
  local ok, overseer = pcall(require, "overseer")
  if not ok then return warn "Overseer is not available" end
  local tasks = overseer.list_tasks {}
  if #tasks == 0 then return vim.notify("Нет задач", vim.log.levels.INFO) end
  tasks[1]:open_output "horizontal"
end

function M.parse_env(path)
  local env = {}
  for _, line in ipairs(vim.fn.readfile(path)) do
    line = line:gsub("^%s*export%s+", "")
    local key, value = line:match "^%s*([%w_]+)%s*=%s*(.-)%s*$"
    if key and not line:match "^%s*#" then
      value = value:gsub('^"(.*)"$', "%1"):gsub("^'(.*)'$", "%1")
      env[key] = value
    end
  end
  return env
end

function M.select_env()
  local root = require("workbench.projects").root()
  local files = vim.fn.globpath(root, ".env*", false, true)
  table.sort(files)
  local choices = { "Без дополнительных переменных" }
  for _, path in ipairs(files) do choices[#choices + 1] = path end
  vim.ui.select(choices, {
    prompt = "Файл окружения",
    format_item = function(item) return item == choices[1] and item or vim.fs.basename(item) end,
  }, function(choice)
    if not choice then return end
    if choice == choices[1] then
      M._env = {}
      return vim.notify("Дополнительные переменные окружения отключены", vim.log.levels.INFO)
    end
    M._env = M.parse_env(choice)
    vim.notify("Окружение: " .. vim.fs.basename(choice) .. " (" .. vim.tbl_count(M._env) .. " переменных)", vim.log.levels.INFO)
  end)
end

function M.select_input()
  local root = require("workbench.projects").root()
  local value = vim.fn.input("Файл стандартного ввода: ", (M._stdin or (root .. "/")), "file")
  if vim.trim(value) == "" then
    M._stdin = nil
    return vim.notify("Стандартный ввод отключён", vim.log.levels.INFO)
  end
  M._stdin = vim.fn.fnamemodify(value, ":p")
  vim.notify("Стандартный ввод: " .. M._stdin, vim.log.levels.INFO)
end

function M.info()
  local tasks = require("overseer").list_tasks {}
  if #tasks == 0 then return "Задач пока нет" end
  local task = tasks[1]
  return string.format("%s · %s · %s", task.name, task.status or "?", task.cwd or "")
end

return M
