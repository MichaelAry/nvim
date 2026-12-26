-- Minimal live preview for static web projects.
-- Uses an external live-server if available, otherwise starts python's http.server.
local M = {}

local job

local function stop()
  if job then
    pcall(vim.fn.jobstop, job)
    job = nil
  end
end

local function open_url(url)
  vim.ui.open(url)
end

function M.start(opts)
  opts = opts or {}
  local projects = require "workbench.projects"
  local root = projects.root()
  local port = opts.port or 5500
  local live = vim.fn.executable "live-server" == 1 and "live-server" or (vim.fn.executable "npx" == 1 and "npx" or nil)
  if live then
    -- Auto-reload mode when live-server is available through PATH or npx.
    if live == "npx" then
      job = vim.fn.jobstart({ "npx", "--yes", "live-server", "--port=" .. port, "--no-browser", root }, { detach = false })
    else
      job = vim.fn.jobstart({ "live-server", "--port=" .. port, "--no-browser", root }, { detach = false })
    end
  elseif vim.fn.executable "python3" == 1 then
    job = vim.fn.jobstart({ "python3", "-m", "http.server", tostring(port), "--directory", root }, { detach = false })
  else
    return vim.notify("Не найдены live-server или python3 для предпросмотра", vim.log.levels.WARN)
  end
  if job <= 0 then return vim.notify("Не удалось запустить сервер предпросмотра", vim.log.levels.ERROR) end
  vim.defer_fn(function()
    open_url("http://127.0.0.1:" .. port)
    vim.notify("Предпросмотр: http://127.0.0.1:" .. port .. " (" .. root .. ")", vim.log.levels.INFO)
  end, 600)
end

function M.stop()
  stop()
  vim.notify("Сервер предпросмотра остановлен", vim.log.levels.INFO)
end

function M.setup()
  vim.api.nvim_create_user_command("WebPreview", function() M.start() end, { desc = "Start static web preview" })
  vim.api.nvim_create_user_command("WebPreviewStop", function() M.stop() end, { desc = "Stop static web preview" })
  vim.api.nvim_create_autocmd("VimLeavePre", { callback = stop })
end

return M
