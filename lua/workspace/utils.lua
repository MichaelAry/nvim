local M = {}

local uv = vim.uv or vim.loop

function M.executable(name)
  return name ~= nil and name ~= "" and vim.fn.executable(name) == 1
end

function M.urlencode(value)
  if type(value) ~= "string" then return "" end
  return (value:gsub("[^%w%-%._~]", function(char)
    return string.format("%%%02X", string.byte(char))
  end))
end

function M.exists(path)
  return path ~= nil and path ~= "" and uv.fs_stat(path) ~= nil
end

function M.is_file(path)
  local stat = path and uv.fs_stat(path)
  return stat ~= nil and stat.type == "file"
end

function M.is_dir(path)
  local stat = path and uv.fs_stat(path)
  return stat ~= nil and stat.type == "directory"
end

function M.notify(message, level, title)
  vim.notify(message, level or vim.log.levels.INFO, { title = title or "Workspace" })
end

function M.expand_path(path)
  if not path or path == "" then return nil end
  path = vim.trim(path)
  if path == "" then return nil end
  path = vim.fn.expand(path)
  local absolute = vim.fn.fnamemodify(path, ":p")
  if #absolute > 1 then absolute = absolute:gsub("[/\\]+$", "") end
  return absolute
end

function M.ensure_dir(path)
  if path and not M.is_dir(path) then
    vim.fn.mkdir(path, "p")
  end
  return path
end

function M.cache_dir(sub)
  return M.ensure_dir(vim.fn.stdpath "cache" .. "/workspace/" .. sub)
end

function M.state_dir(sub)
  return M.ensure_dir(vim.fn.stdpath "state" .. "/workspace/" .. sub)
end

function M.sha256(value)
  return vim.fn.sha256(value)
end

function M.file_stamp(path)
  local stat = uv.fs_stat(path)
  if not stat then return "missing" end
  local mtime = stat.mtime and (stat.mtime.sec or stat.mtime) or 0
  return string.format("%d:%d", mtime, stat.size or 0)
end

--- Remove oldest files from a cache directory until both limits are respected.
function M.prune_dir(dir, max_files, max_bytes)
  max_files = max_files or 100
  max_bytes = max_bytes or 0
  local files = {}
  local scan = uv.fs_scandir(dir)
  if not scan then return end
  while true do
    local name, kind = uv.fs_scandir_next(scan)
    if not name then break end
    local path = dir .. "/" .. name
    local stat = uv.fs_stat(path)
    if kind == "file" or (stat and stat.type == "file") then
      files[#files + 1] = { path = path, mtime = stat and stat.mtime and stat.mtime.sec or 0, size = stat and stat.size or 0 }
    end
  end
  table.sort(files, function(a, b) return a.mtime < b.mtime end)
  local total = 0
  for _, item in ipairs(files) do total = total + item.size end
  local count = #files
  local index = 1
  while index <= #files and (count > max_files or (max_bytes > 0 and total > max_bytes)) do
    local item = files[index]
    if vim.fn.delete(item.path) == 0 then
      count = count - 1
      total = total - item.size
    end
    index = index + 1
  end
end

function M.open_external(target, app)
  if not target or target == "" then return false end
  app = app or "xdg-open"
  if app == "xdg-open" or not M.executable(app) then
    local ok, err = pcall(vim.ui.open, target)
    if not ok then
      M.notify("Could not open externally: " .. tostring(err), vim.log.levels.ERROR, "External")
      return false
    end
    return true
  end
  local ok, job = pcall(vim.fn.jobstart, { app, target }, { detach = true })
  if not ok or job <= 0 then
    M.notify("Could not launch external application: " .. app, vim.log.levels.ERROR, "External")
    return false
  end
  return true
end

function M.get_visual_text()
  local mode = vim.fn.mode()
  if vim.fn.exists "*getregion" == 1 then
    local ok, lines = pcall(vim.fn.getregion, vim.fn.getpos "v", vim.fn.getpos ".", { type = mode })
    if ok and type(lines) == "table" then return table.concat(lines, "\n") end
  end
  return vim.fn.expand "<cword>"
end

local function trim_url(token)
  token = token:gsub("^[<(%[]+", "")
  while token:match "[%).,;:!?%]>\"']$" do
    local before = token
    token = token:sub(1, -2)
    if token == before then break end
  end
  return token
end

--- Find the URL-like token covering the cursor on the current line.
function M.url_under_cursor()
  local line = vim.api.nvim_get_current_line()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local pos = cursor[2] + 1
  local patterns = {
    "http://[^%s<>\"']+",
    "https://[^%s<>\"']+",
    "file://[^%s<>\"']+",
    "www%.[^%s<>\"']+",
    "localhost:%d+[^%s<>\"']*",
    "127%.0%.0%.1:%d+[^%s<>\"']*",
  }
  for _, pattern in ipairs(patterns) do
    local init = 1
    while true do
      local start, finish = line:find(pattern, init)
      if not start then break end
      if pos >= start and pos <= finish then
        return trim_url(line:sub(start, finish))
      end
      init = finish + 1
    end
  end
end

function M.extract_target(text)
  if not text then return nil end
  text = vim.trim(text)
  if text == "" then return nil end
  local token = text:match "(https://[^%s<>\"']+)" or text:match "(http://[^%s<>\"']+)" or text:match "(file://[^%s<>\"']+)" or text:match "(www%.[^%s<>\"']+)"
  if token then return trim_url(token) end
  token = text:match "(localhost:%d+[^%s<>\"']*)" or text:match "(127%.0%.0%.1:%d+[^%s<>\"']*)"
  if token then return trim_url(token) end
  -- Treat a single whitespace-free token as a possible path/hostname.
  if not text:find "%s" then return text end
  return nil
end

--- Prompt with the existing Snacks picker when available; fallback to input completion.
function M.pick_file(opts, on_select)
  if type(opts) == "string" then opts = { title = opts } end
  opts = opts or {}
  local title = opts.title or "Select file"
  local cwd = opts.cwd or vim.fn.getcwd()
  local finished = false
  local function finish(value)
    if finished then return end
    finished = true
    on_select(value)
  end
  local ok = pcall(function()
    local Snacks = require "snacks"
    Snacks.picker.pick("files", {
      title = title,
      cwd = cwd,
      confirm = function(picker, item)
        local path = item and (item.file or item.path)
        if finished then return end
        finished = true
        pcall(picker.close, picker)
        on_select(path)
      end,
      on_close = function() finish(nil) end,
    })
  end)
  if not ok then
    local default = opts.default or (cwd:gsub("/$", "") .. "/")
    local value = vim.fn.input(title .. ": ", default, "file")
    value = vim.trim(value)
    finish(value ~= "" and value or nil)
  end
end

function M.input(prompt, default, on_confirm)
  local ok = pcall(vim.ui.input, { prompt = prompt, default = default or "" }, function(value)
    if value == nil then
      on_confirm(nil)
    else
      on_confirm(value)
    end
  end)
  if not ok then
    local value = vim.fn.input(prompt .. ": ", default or "")
    if value == "" then on_confirm(nil) else on_confirm(value) end
  end
end

return M
