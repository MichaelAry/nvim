local M = {}

local function backup_dir() return vim.fn.stdpath "state" .. "/config-backups" end

local function archive_name(prefix)
  if prefix and prefix ~= "" then return prefix .. "-" .. os.date "%Y%m%d-%H%M%S" .. ".tar.gz" end
  return os.date "%Y%m%d-%H%M%S" .. ".tar.gz"
end

local backup_items = {
  "init.lua",
  "lua",
  "lazy-lock.json",
  "after",
  "colors",
  "snippets",
  "scripts",
  ".luarc.json",
  ".stylua.toml",
  ".neoconf.json",
  "README.md",
  "KEYMAPS.md",
  "selene.toml",
}

function M.list()
  local dir = backup_dir()
  local files = vim.fn.glob(dir .. "/*.tar.gz", false, true)
  table.sort(files, function(a, b)
    local ta = vim.fn.getftime(a)
    local tb = vim.fn.getftime(b)
    if ta == tb then return a > b end
    return ta > tb
  end)
  return files
end

function M.prune(keep)
  local cfg = require "config"
  keep = keep or cfg.backups.keep or 15
  local files = M.list()
  for i = keep + 1, #files do
    local path = files[i]
    -- Always keep pre-restore safety copies.
    if not vim.fs.basename(path):match "^prerestore%-" then vim.fn.delete(path) end
  end
end

function M.create(opts)
  opts = opts or {}
  local cfg = require "config"
  if not cfg.backups.enabled and not opts.force then return nil end
  local dir = backup_dir()
  vim.fn.mkdir(dir, "p", 448)
  local file = dir .. "/" .. archive_name(opts.prefix)
  local config_dir = vim.fn.stdpath "config"
  local cmd = { "tar", "-czf", file, "-C", config_dir }
  for _, name in ipairs(backup_items) do
    if vim.uv.fs_stat(config_dir .. "/" .. name) then table.insert(cmd, name) end
  end
  -- Local overrides are intentionally not included in Git, but a backup should keep them.
  if vim.uv.fs_stat(config_dir .. "/lua/local.lua") then table.insert(cmd, "lua/local.lua") end
  -- Avoid duplicate lua/local.lua when lua directory is already archived.
  local seen, filtered = {}, {}
  for _, item in ipairs(cmd) do
    if item == "lua/local.lua" and seen["lua"] then
      -- tar already includes it through lua/, so skip only if it is a duplicate argument.
    else
      if not seen[item] then
        seen[item] = true
        filtered[#filtered + 1] = item
      end
    end
  end
  cmd = filtered
  local result = vim.system(cmd, { text = true }):wait()
  if result.code ~= 0 then
    vim.notify(result.stderr or "Backup failed", vim.log.levels.ERROR, { title = "ConfigBackup" })
    return nil
  end
  M.prune()
  vim.notify("Config saved to " .. file, vim.log.levels.INFO, { title = "ConfigBackup" })
  return file
end

function M.restore(path)
  local files = M.list()
  if not path then
    if #files == 0 then return vim.notify("No configuration backups found", vim.log.levels.WARN) end
    vim.ui.select(files, {
      prompt = "Выберите архив конфигурации",
      format_item = function(item) return vim.fs.basename(item) end,
    }, function(choice)
      if choice then M.restore(choice) end
    end)
    return
  end
  if vim.fn.confirm("Восстановить конфигурацию из " .. vim.fs.basename(path) .. "?", "&Да\n&Нет", 2) ~= 1 then return end
  local safety = M.create { prefix = "prerestore", force = true }
  if not safety then return end
  local result = vim.system({ "tar", "-xzf", path, "-C", vim.fn.stdpath "config" }, { text = true }):wait()
  if result.code ~= 0 then
    return vim.notify(result.stderr or "Restore failed", vim.log.levels.ERROR, { title = "ConfigRestore" })
  end
  vim.notify(
    "Конфигурация восстановлена. Перезапустите Neovim и при необходимости выполните :Lazy restore.",
    vim.log.levels.INFO,
    { title = "ConfigRestore" }
  )
end

function M.setup()
  vim.api.nvim_create_user_command("ConfigBackup", function() M.create() end, { desc = "Back up configuration" })
  vim.api.nvim_create_user_command("ConfigBackups", function()
    local files = M.list()
    if #files == 0 then return vim.notify("No configuration backups found", vim.log.levels.INFO) end
    local lines = { "# Резервные копии конфигурации", "", "Каталог: `" .. backup_dir() .. "`", "" }
    for _, file in ipairs(files) do
      table.insert(lines, "- `" .. vim.fs.basename(file) .. "` — " .. os.date("%Y-%m-%d %H:%M:%S", vim.fn.getftime(file)))
    end
    vim.cmd "new"
    vim.bo.buftype = "nofile"
    vim.bo.bufhidden = "wipe"
    vim.bo.swapfile = false
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.bo.modifiable = false
    vim.bo.filetype = "markdown"
    vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = 0, silent = true })
  end, { desc = "List configuration backups" })
  vim.api.nvim_create_user_command("ConfigRestore", function(args) M.restore(args.args ~= "" and args.args or nil) end, {
    nargs = "?",
    complete = function(_, line)
      return vim.tbl_filter(function(path) return vim.startswith(path, line) end, M.list())
    end,
    desc = "Restore configuration from backup",
  })
end

return M
