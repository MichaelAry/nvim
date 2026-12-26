local M = {}

local function warn(text) vim.notify(text, vim.log.levels.WARN, { title = "Run" }) end

local function tool(name)
  local dir = vim.fs.root(0, "node_modules")
  local bin = dir and dir .. "/node_modules/.bin/" .. name
  return bin and vim.fn.executable(bin) == 1 and bin or name
end

-- Pass argv directly. For compiled programs, chain only a successful build
-- to the executable, escaping each argument separately for the shell.
local function compile(argv, out, build)
  vim.list_extend(argv, { "-o", out })
  if build then return argv end
  return table.concat(vim.tbl_map(vim.fn.shellescape, argv), " ") .. " && " .. vim.fn.shellescape(out)
end

function M.cache(file) return vim.fn.stdpath "cache" .. "/run/" .. vim.fn.sha256(file):sub(1, 16) end

local function command(ft, file, dir, build)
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
    local python = require "workbench.python"(dir)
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
  else
    warn "Use :OverseerRun to select a project task"
  end
end

function M.start(build)
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.bo.buftype ~= "" then return warn "Open a source file first" end
  vim.cmd.update()
  local dir = vim.fs.dirname(file)
  local cmd = command(vim.bo.filetype, file, dir, build)
  if not cmd then return end
  if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 0 then return warn("Missing command: " .. cmd[1]) end
  local task = require("overseer").new_task {
    name = (build and "Build " or "Run ") .. vim.fs.basename(file),
    cmd = cmd,
    cwd = dir,
  }
  if task:start() then
    task:open_output "horizontal"
  else
    warn "Task did not start. See :OverseerInfo"
  end
end

return M
