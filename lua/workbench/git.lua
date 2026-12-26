local M = {}

local function git_cmd(args, cwd)
  local result = vim.system(vim.list_extend({ "git", "-C", cwd }, args), { text = true }):wait()
  return result.code == 0 and vim.trim(result.stdout or "") or nil, result.stderr
end

function M.worktrees()
  local projects = require "workbench.projects"
  local root = projects.root()
  local output = git_cmd({ "worktree", "list", "--porcelain" }, root)
  if not output then return vim.notify("Не удалось получить список worktree", vim.log.levels.WARN) end
  local paths = {}
  for line in output:gmatch "[^\n]+" do
    local path = line:match "^worktree (.+)$"
    if path then paths[#paths + 1] = path end
  end
  if #paths == 0 then return vim.notify("Worktree не найдены", vim.log.levels.INFO) end
  vim.ui.select(paths, { prompt = "Перейти в worktree" }, function(choice)
    if choice then projects.switch(choice) end
  end)
end

function M.worktree_add()
  local projects = require "workbench.projects"
  local root = projects.root()
  local default = vim.fs.dirname(root) .. "/" .. vim.fs.basename(root) .. "-wt"
  local path = vim.fn.input("Путь нового worktree: ", default)
  if vim.trim(path) == "" then return end
  path = vim.fn.fnamemodify(path, ":p"):gsub("/$", "")
  local branch = vim.fn.input("Ветка (новая или существующая): ")
  if vim.trim(branch) == "" then return end
  local exists = git_cmd({ "rev-parse", "--verify", branch }, root)
  local args = exists and { "worktree", "add", path, branch } or { "worktree", "add", "-b", branch, path }
  local result = vim.system(vim.list_extend({ "git", "-C", root }, args), { text = true }):wait()
  if result.code ~= 0 then
    return vim.notify(result.stderr or "Не удалось создать worktree", vim.log.levels.ERROR)
  end
  vim.notify("Worktree создан: " .. path, vim.log.levels.INFO)
  projects.switch(path)
end

function M.compare()
  local projects = require "workbench.projects"
  local root = projects.root()
  local branch = vim.fn.input("Сравнить с веткой: ", "main")
  if vim.trim(branch) == "" then return end
  vim.cmd("DiffviewOpen HEAD..." .. vim.fn.fnameescape(branch))
end

function M.line_history()
  local projects = require "workbench.projects"
  local root = projects.root()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then return vim.notify("Файл не сохранён", vim.log.levels.WARN) end
  local mode = vim.fn.mode()
  local first, last
  if mode:match "[vV\22]" then
    first, last = vim.fn.line "v", vim.fn.line "."
  else
    first, last = vim.fn.line ".", vim.fn.line "."
  end
  if first > last then first, last = last, first end
  local rel = vim.fn.fnamemodify(file, ":.")
  local result = vim.system(
    { "git", "-C", root, "log", "--oneline", "--no-color", "-L", string.format("%d,%d:%s", first, last, rel) },
    { text = true }
  ):wait()
  if result.code ~= 0 then
    return vim.notify(result.stderr or "Не удалось получить историю строки", vim.log.levels.WARN)
  end
  local lines = vim.split(result.stdout or "", "\n", { trimempty = true })
  if #lines == 0 then return vim.notify("История не найдена", vim.log.levels.INFO) end
  vim.cmd "new"
  vim.bo.buftype = "nofile"
  vim.bo.bufhidden = "wipe"
  vim.bo.swapfile = false
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.modifiable = false
  vim.bo.filetype = "git"
  vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = 0, silent = true })
end

return M
