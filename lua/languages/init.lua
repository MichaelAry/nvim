local M = {}

local modules = {
  "bash",
  "cpp",
  "data",
  "dotnet",
  "go",
  "java",
  "latex",
  "lua",
  "markdown",
  "python",
  "rust",
  "sql",
  "web",
}

function M.all()
  local result = {}
  for _, name in ipairs(modules) do
    local ok, mod = pcall(require, "languages." .. name)
    if ok and type(mod) == "table" then result[name] = mod end
  end
  return result
end

function M.lsp()
  local config = {}
  for _, mod in pairs(M.all()) do
    if type(mod.lsp) == "table" then config = vim.tbl_deep_extend("force", config, mod.lsp) end
  end
  return config
end

function M.parsers()
  local result, seen = {}, {}
  for _, mod in pairs(M.all()) do
    for _, parser in ipairs(mod.parsers or {}) do
      if not seen[parser] then
        seen[parser] = true
        result[#result + 1] = parser
      end
    end
  end
  return result
end

return M
