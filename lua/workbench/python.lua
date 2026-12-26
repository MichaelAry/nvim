local M = {}

local function state_path() return vim.fn.stdpath "state" .. "/python-envs.json" end

local function load_state()
  local path = state_path()
  if vim.uv.fs_stat(path) then
    local ok, content = pcall(vim.fn.readfile, path)
    if ok and content then
      local decoded_ok, decoded = pcall(vim.json.decode, table.concat(content, "\n"))
      if decoded_ok and type(decoded) == "table" then return decoded end
    end
  end
  return {}
end

local function save_state(state)
  local path = state_path()
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  local ok, encoded = pcall(vim.json.encode, state)
  if ok then vim.fn.writefile({ encoded }, path) end
end

local function candidates(root)
  local base = vim.fs.root(root or 0, { ".venv", "venv", ".git" })
  local exe = vim.fn.has "win32" == 1 and "/Scripts/python.exe" or "/bin/python"
  local dirs = {}
  if base then dirs = { base .. "/.venv", base .. "/venv" } end
  for _, name in ipairs { "VIRTUAL_ENV", "CONDA_PREFIX" } do
    if vim.env[name] then table.insert(dirs, vim.env[name]) end
  end
  local seen, result = {}, {}
  for _, dir in ipairs(dirs) do
    local path = dir .. exe
    if not seen[path] and vim.fn.executable(path) == 1 then
      seen[path] = true
      result[#result + 1] = path
    end
  end
  return result, base
end

local function root_key(root)
  local base = vim.fs.root(root or 0, { ".venv", "venv", ".git" })
  return base or vim.fn.fnamemodify(vim.fn.getcwd(), ":p"):gsub("/$", "")
end

function M.resolve(root)
  local key = root_key(root)
  local saved = load_state()[key]
  if saved and vim.fn.executable(saved) == 1 then return saved end
  local list = candidates(root)
  if list[1] then return list[1] end
  return vim.fn.executable "python3" == 1 and "python3" or "python"
end

function M.restart_lsp()
  local stopped = false
  for _, client in ipairs(vim.lsp.get_clients { bufnr = 0 }) do
    if client.name == "pyright" or client.name == "ruff" then
      client:stop(true)
      stopped = true
    end
  end
  if stopped then
    vim.defer_fn(function()
      if vim.api.nvim_buf_is_valid(0) then pcall(vim.cmd, "edit") end
    end, 150)
  end
end

function M.select()
  local root = require("workbench.projects").root()
  local list, base = candidates(root)
  local options = {}
  for _, path in ipairs(list) do options[#options + 1] = path end
  local fallback = vim.fn.executable "python3" == 1 and "python3" or "python"
  options[#options + 1] = fallback .. " (системный)"
  options[#options + 1] = "Указать путь вручную"
  vim.ui.select(options, {
    prompt = "Python для проекта " .. root,
    format_item = function(item) return item end,
  }, function(choice)
    if not choice then return end
    local path
    if choice == options[#options] then
      path = vim.fn.input("Путь к python: ", base and (base .. "/.venv/bin/python") or "")
      if vim.trim(path) == "" then return end
    else
      path = vim.trim(choice:gsub("%s+%(системный%)$", ""))
    end
    local state = load_state()
    state[root_key(root)] = path
    save_state(state)
    vim.notify("Python окружение: " .. path, vim.log.levels.INFO, { title = "Python" })
    M.restart_lsp()
  end)
end

function M.setup()
  vim.api.nvim_create_user_command("PythonSelectEnv", function() M.select() end, { desc = "Select Python environment" })
end

return setmetatable(M, {
  __call = function(_, root) return M.resolve(root) end,
})
