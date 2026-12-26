-- Resolve per project, without changing PATH for other open projects.
return function(root)
  local base = vim.fs.root(root or 0, { ".venv", "venv", ".git" })
  local exe = vim.fn.has "win32" == 1 and "/Scripts/python.exe" or "/bin/python"
  local dirs = {}
  if base then dirs = { base .. "/.venv", base .. "/venv" } end
  for _, name in ipairs { "VIRTUAL_ENV", "CONDA_PREFIX" } do
    if vim.env[name] then table.insert(dirs, vim.env[name]) end
  end
  for _, dir in ipairs(dirs) do
    if vim.fn.executable(dir .. exe) == 1 then return dir .. exe end
  end
  return vim.fn.executable "python3" == 1 and "python3" or "python"
end
