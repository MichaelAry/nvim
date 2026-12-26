local M = {}

function M.restore()
  if vim.fn.argc(-1) > 0 or vim.env.NVIM_NO_RESTORE == "1" or #vim.api.nvim_list_uis() == 0 then return end
  for _, arg in ipairs(vim.v.argv) do
    if arg:match "^%+" or arg:match "^%-[cS]" or arg == "-" or arg == "--cmd" then return end
  end
  local cwd = vim.fn.getcwd()
  if cwd == vim.env.HOME or vim.bo.modified or vim.api.nvim_buf_get_name(0) ~= "" then return end
  if #vim.fn.getbufinfo { bufmodified = 1 } > 0 then return end
  if vim.bo.buftype ~= "" and vim.bo.filetype ~= "snacks_dashboard" then return end
  local ok, err = pcall(require("resession").load, cwd, { dir = "dirsession", silence_errors = true })
  if not ok then vim.notify(err, vim.log.levels.WARN) end
end

local last
function M.backup()
  local dir = vim.fn.stdpath "state" .. "/config-backups"
  vim.fn.mkdir(dir, "p", 448)
  local file = dir .. "/" .. os.date "%Y%m%d-%H%M%S" .. ".tar.gz"
  -- Sync also triggers an update event.
  if last == file then return end
  local cmd = { "tar", "-czf", file, "-C", vim.fn.stdpath "config" }
  for _, name in ipairs {
    "init.lua",
    "lua",
    "lazy-lock.json",
    "after",
    "colors",
    "snippets",
    ".luarc.json",
    ".stylua.toml",
    ".neoconf.json",
    "README.md",
  } do
    if vim.uv.fs_stat(vim.fn.stdpath "config" .. "/" .. name) then table.insert(cmd, name) end
  end
  local result = vim.system(cmd, { text = true }):wait()
  if result.code ~= 0 then return vim.notify(result.stderr, vim.log.levels.ERROR) end
  last = file
  vim.notify("Config saved to " .. file)
end

return M
