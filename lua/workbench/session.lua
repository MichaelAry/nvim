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

-- Kept for backwards compatibility; implementation lives in workbench.backup.
function M.backup() return require("workbench.backup").create() end

return M
