local utils = require "workspace.utils"

local M = {}

local did_setup = false
local text_buffers = {}
local gui_buffers = {}
local last_buffer = nil
local gui_available_cache = nil
local shoji_module = nil
local shoji_ready = false

local function cfg() return require("config").workspace.browser end

local function recent_file()
  local ok, path = pcall(utils.state_dir, "browser")
  return ok and (path .. "/recent.json") or nil
end

local function load_recent()
  local path = recent_file()
  if not path then return {} end
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok or not lines or #lines == 0 then return {} end
  local decoded_ok, decoded = pcall(vim.json.decode, table.concat(lines, "\n"))
  if decoded_ok and type(decoded) == "table" then return decoded end
  return {}
end

local function record_recent(value)
  if not value or value == "" then return end
  local list = load_recent()
  for i, item in ipairs(list) do
    if item == value then
      table.remove(list, i)
      break
    end
  end
  table.insert(list, 1, value)
  while #list > 50 do
    table.remove(list)
  end
  local path = recent_file()
  if path then
    local ok, encoded = pcall(vim.json.encode, list)
    if ok then pcall(vim.fn.writefile, { encoded }, path) end
  end
end

function M.recent_urls()
  local list = load_recent()
  local result = {}
  for _, item in ipairs(list) do
    if type(item) == "string" then result[#result + 1] = item end
  end
  return result
end

function M.text_browser()
  local wanted = cfg().text_browser or "auto"
  local order = wanted ~= "auto" and { wanted } or { "w3m", "lynx", "elinks" }
  for _, name in ipairs(order) do
    if utils.executable(name) then return name end
  end
  return nil
end

function M.shoji_bin()
  local bin = cfg().graphical.shoji_bin or "shoji"
  if utils.executable(bin) then return bin end
  return nil
end

local function wrapper_uses_docker(bin_path)
  local ok, lines = pcall(vim.fn.readfile, bin_path, "", 30)
  if not ok or not lines then return false end
  local content = table.concat(lines, "\n")
  return content:find("docker", 1, true) ~= nil or content:find("DOCKER", 1, true) ~= nil
end

function M.gui_available(force)
  if gui_available_cache and not force then return gui_available_cache.ok, gui_available_cache.reason end
  local bcfg = cfg()
  if bcfg.enabled == false then
    gui_available_cache = { ok = false, reason = "browser integration is disabled" }
    return false, gui_available_cache.reason
  end
  local function fail(reason)
    gui_available_cache = { ok = false, reason = reason }
    return false, reason
  end
  if bcfg.graphical.enabled == false then return fail "graphical browser is disabled in configuration" end
  if type(vim.api.nvim_ui_send) ~= "function" then return fail "Neovim has no nvim_ui_send API" end
  if #vim.api.nvim_list_uis() == 0 then return fail "no attached terminal UI (headless session)" end
  local term = (vim.env.TERM or ""):lower()
  local is_kitty = vim.env.KITTY_WINDOW_ID ~= nil or term:find("kitty", 1, true) ~= nil or (vim.env.TERM_PROGRAM or ""):lower():find("kitty", 1, true) ~= nil
  local is_ghostty = term:find("ghostty", 1, true) ~= nil or vim.env.GHOSTTY_RESOURCES_DIR ~= nil or (vim.env.TERM_PROGRAM or ""):lower():find("ghostty", 1, true) ~= nil
  if not (is_kitty or is_ghostty) then return fail "terminal is not kitty or ghostty (kitty graphics + unicode placeholders required)" end
  if vim.env.TMUX and vim.env.TMUX ~= "" then return fail "shoji does not support tmux yet" end
  local bin = M.shoji_bin()
  if not bin then return fail "shoji launcher is not installed or not executable" end
  local bin_path = vim.fn.exepath(bin)
  if wrapper_uses_docker(bin_path) then
    if not utils.executable "docker" then return fail "docker is required for the shoji container" end
    local image = bcfg.graphical.container_image or "shoji:0.4.0"
    local ok, result = pcall(vim.system, { "docker", "image", "inspect", image }, { text = true, timeout = 4000 })
    if not ok or not result then return fail "failed to query docker" end
    local out = result:wait()
    if out.code ~= 0 then return fail ("container image is missing: " .. image) end
  end
  gui_available_cache = { ok = true, reason = nil }
  return true
end

function M.shoji()
  if shoji_module then return shoji_module end
  local lazy_dir = vim.fn.stdpath "data" .. "/lazy/shoji/nvim"
  if not utils.is_dir(lazy_dir) then
    return nil, "shoji plugin is not installed (run :Lazy install)"
  end
  if not vim.tbl_contains(vim.opt.runtimepath:get(), lazy_dir) then
    vim.opt.runtimepath:append(lazy_dir)
  end
  local ok, module = pcall(require, "shoji")
  if not ok then return nil, tostring(module) end
  if not shoji_ready then
    module.setup { bin = M.shoji_bin(), command = true }
    shoji_ready = true
  end
  shoji_module = module
  return module
end

function M.search_url(query)
  local bcfg = cfg()
  local prefix = bcfg.search_url
  if not prefix or prefix == "" then
    local engines = {
      duckduckgo = "https://duckduckgo.com/?q=",
      google = "https://www.google.com/search?q=",
      startpage = "https://www.startpage.com/sp/search?query=",
      wikipedia = "https://en.wikipedia.org/w/index.php?search=",
      yandex = "https://yandex.com/search/?text=",
    }
    prefix = engines[bcfg.search_engine or "duckduckgo"] or engines.duckduckgo
  end
  if prefix:find("%%s", 1, true) then
    return prefix:gsub("%%s", utils.urlencode(query))
  end
  return prefix .. utils.urlencode(query)
end

--- Normalize a URL, hostname, localhost address or local file path.
function M.normalize(target)
  if type(target) ~= "string" then return nil, "empty target" end
  target = vim.trim(target)
  if target == "" then return nil, "empty target" end
  if target:find "[\r\n]" then return nil, "target contains a line break" end
  local lower = target:lower()
  if lower:match "^http://" or lower:match "^https://" or lower:match "^about:" then
    return { kind = "url", value = target, display = target }
  end
  if lower:match "^file://" then
    local ok, path = pcall(vim.uri_to_fname, target)
    if ok and path and utils.is_file(path) then
      return { kind = "file", value = utils.expand_path(path), display = target }
    end
    return { kind = "url", value = target, display = target }
  end
  if lower:match "^[%a][%w+.-]*://" then
    return { kind = "url", value = target, display = target }
  end
  local function is_local_host(value)
    if value == "localhost" or value:match "^localhost[:/?#]" then return true end
    if value == "127.0.0.1" or value:match "^127%.0%.0%.1[:/?#]" then return true end
    if value == "[::1]" or value:match "^%[::1%][:/?#]" then return true end
    local hostport = value:match "^([^/?#]+)"
    if not hostport then return false end
    local host = hostport:gsub(":%d+$", "")
    if host:match "^%d+%.%d+%.%d+%.%d+$" then return true end
    if host:match "^[%w][%w%-%.]*%.[%a][%a]+$" then return true end
    return false
  end
  if is_local_host(target) then
    local url = "http://" .. target
    return { kind = "url", value = url, display = url }
  end
  local expanded = utils.expand_path(target)
  if expanded and utils.is_file(expanded) then
    return { kind = "file", value = expanded, display = expanded }
  end
  if target:match "^www%." then
    local url = "http://" .. target
    return { kind = "url", value = url, display = url }
  end
  return nil, "not a valid URL or existing file: " .. target
end

local function create_window(mode)
  if mode == "vsplit" then
    vim.cmd "vsplit"
  elseif mode == "hsplit" or mode == "split" then
    vim.cmd "split"
  elseif mode == "tab" then
    vim.cmd "tabnew"
  end
  return vim.api.nvim_get_current_win()
end

local function close_viewer_buffer(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  local wins = vim.fn.win_findbuf(buf)
  if #wins == 0 then
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
    return
  end
  local cur = vim.api.nvim_get_current_win()
  local target_win = vim.tbl_contains(wins, cur) and cur or wins[1]
  local tab = vim.api.nvim_win_get_tabpage(target_win)
  if #vim.api.nvim_tabpage_list_wins(tab) > 1 then
    pcall(vim.api.nvim_win_close, target_win, true)
  else
    local newbuf = vim.api.nvim_create_buf(true, false)
    pcall(vim.api.nvim_win_set_buf, target_win, newbuf)
    if vim.api.nvim_buf_is_valid(buf) then pcall(vim.api.nvim_buf_delete, buf, { force = true }) end
  end
end

local function start_insert_deferred()
  vim.schedule(function()
    if vim.fn.mode() == "n" then pcall(vim.cmd, "startinsert") end
  end)
end

local function send_text_key(buf, keys, resume)
  local state = text_buffers[buf]
  if not (state and state.job) then return false end
  pcall(vim.fn.chansend, state.job, keys)
  if resume then start_insert_deferred() end
  return true
end

local function setup_text_maps(buf)
  local function map(lhs, fn, desc)
    vim.keymap.set("n", lhs, fn, { buffer = buf, silent = true, desc = desc })
  end
  map("q", function() M.close_buffer(buf) end, "Close text browser")
  map("i", function() start_insert_deferred() end, "Resume text browser input")
  map("<CR>", function() start_insert_deferred() end, "Resume text browser input")
  map("r", function() send_text_key(buf, "\018", false) end, "Reload text browser page")
  map("h", function() send_text_key(buf, "\027[D", false) end, "Text browser: back")
  map("<Left>", function() send_text_key(buf, "\027[D", false) end, "Text browser: back")
  map("l", function() send_text_key(buf, "\027[C", false) end, "Text browser: forward / follow link")
  map("<Right>", function() send_text_key(buf, "\027[C", false) end, "Text browser: forward / follow link")
  map("/", function() send_text_key(buf, "/", true) end, "Search within text browser page")
end

local function open_text(target, local_file, mode)
  local name = M.text_browser()
  if not name then
    utils.notify("No text browser found (install w3m, lynx or elinks)", vim.log.levels.ERROR, "Browser")
    return nil
  end
  local win = create_window(mode)
  vim.api.nvim_set_current_win(win)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.api.nvim_win_set_buf(win, buf)
  local argument = local_file or target
  local cmd = { name, argument }
  local state = { url = target, file = local_file, browser = name, win = win, closing = false }
  text_buffers[buf] = state
  local job = vim.fn.jobstart(cmd, {
    term = true,
    on_exit = function(job_id, code)
      vim.schedule(function()
        local current = text_buffers[buf]
        if current and current.job == job_id then
          text_buffers[buf] = nil
        end
        if current and current.closing then return end
        if vim.api.nvim_buf_is_valid(buf) then
          if #vim.fn.win_findbuf(buf) > 0 then
            close_viewer_buffer(buf)
          else
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
        end
        if code and code ~= 0 and current and not current.closing then
          utils.notify("Text browser exited with code " .. tostring(code), vim.log.levels.WARN, "Browser")
        end
      end)
    end,
  })
  if job <= 0 then
    text_buffers[buf] = nil
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
    utils.notify("Failed to start text browser: " .. name, vim.log.levels.ERROR, "Browser")
    return nil
  end
  state.job = job
  vim.bo[buf].filetype = "browser_text"
  vim.b[buf].workspace_browser = "text"
  vim.b[buf].workspace_browser_url = target
  setup_text_maps(buf)
  last_buffer = buf
  record_recent(local_file or target)
  start_insert_deferred()
  return buf
end

local function open_gui(target, local_file, mode)
  local ok, reason = M.gui_available()
  if not ok then
    utils.notify("Graphical browser unavailable: " .. tostring(reason), vim.log.levels.WARN, "Browser")
    return nil
  end
  local shoji, err = M.shoji()
  if not shoji then
    utils.notify("Shoji integration unavailable: " .. tostring(err), vim.log.levels.ERROR, "Browser")
    return nil
  end
  if cfg().graphical.docker then vim.env.SHOJI_DOCKER = cfg().graphical.docker end
  if cfg().graphical.container_image then vim.env.SHOJI_IMAGE = cfg().graphical.container_image end
  local win_before = vim.api.nvim_get_current_win()
  local tab_before = vim.api.nvim_get_current_tabpage()
  local win = create_window(mode)
  vim.api.nvim_set_current_win(win)
  local open_target = local_file or target
  local opts = local_file and { file = local_file } or nil
  local success, buf = pcall(shoji.open, open_target, opts)
  if not success or not buf then
    if win ~= win_before and vim.api.nvim_win_is_valid(win) then
      pcall(vim.api.nvim_win_close, win, true)
    end
    if tab_before ~= vim.api.nvim_get_current_tabpage() and vim.api.nvim_tabpage_is_valid(tab_before) then
      pcall(vim.api.nvim_set_current_tabpage, tab_before)
    end
    utils.notify("Failed to open shoji: " .. (success and "unknown error" or tostring(buf)), vim.log.levels.ERROR, "Browser")
    return nil
  end
  gui_buffers[buf] = { url = target, file = local_file }
  vim.b[buf].workspace_browser = "gui"
  vim.b[buf].workspace_browser_url = target
  last_buffer = buf
  record_recent(local_file or target)
  return buf
end

local function open_internal(entry, mode, requested_backend)
  local bcfg = cfg()
  local backend = requested_backend or bcfg.backend or "auto"
  if backend == "external" then
    return M.external(entry.kind == "file" and entry.value or entry.value)
  end
  if backend == "text" then
    return open_text(entry.value, entry.kind == "file" and entry.value or nil, mode)
  end
  if backend == "graphical" or backend == "gui" then
    local ok, reason = M.gui_available()
    if ok then
      return open_gui(entry.value, entry.kind == "file" and entry.value or nil, mode)
    end
    utils.notify("Graphical browser unavailable (" .. tostring(reason) .. "); using text browser", vim.log.levels.WARN, "Browser")
    return open_text(entry.value, entry.kind == "file" and entry.value or nil, mode)
  end
  -- auto: prefer graphical only when the terminal/runtime supports it
  local gui_ok = M.gui_available()
  if gui_ok then
    return open_gui(entry.value, entry.kind == "file" and entry.value or nil, mode)
  end
  return open_text(entry.value, entry.kind == "file" and entry.value or nil, mode)
end

function M.open(target, opts)
  opts = opts or {}
  if cfg().enabled == false then
    utils.notify("Browser integration is disabled in config.workspace.browser.enabled", vim.log.levels.INFO, "Browser")
    return nil
  end
  if not target or vim.trim(target) == "" then
    local value = vim.fn.input("URL or file: ", cfg().home or "https://duckduckgo.com/")
    if type(value) ~= "string" or vim.trim(value) == "" then return nil end
    target = value
  end
  local entry, err = M.normalize(target)
  if not entry then
    utils.notify(err, vim.log.levels.ERROR, "Browser")
    return nil
  end
  local mode = opts.mode or "current"
  if mode == "split" then mode = "hsplit" end
  return open_internal(entry, mode, opts.backend)
end

function M.open_gui(target, opts)
  opts = vim.tbl_extend("force", opts or {}, { backend = "graphical" })
  return M.open(target, opts)
end

function M.open_text(target, opts)
  opts = vim.tbl_extend("force", opts or {}, { backend = "text" })
  return M.open(target, opts)
end

function M.open_under_cursor(mode)
  local mode_now = vim.fn.mode()
  local token
  if mode_now:match "[vV\22]" then
    token = utils.extract_target(utils.get_visual_text())
  else
    token = utils.url_under_cursor()
  end
  if not token or token == "" then
    utils.notify("No URL under cursor or in selection", vim.log.levels.WARN, "Browser")
    return nil
  end
  return M.open(token, { mode = mode or "current" })
end

function M.search(query, opts)
  query = query and vim.trim(query) or ""
  if query == "" then
    query = vim.trim(vim.fn.input "Search the web: ")
  end
  if query == "" then return nil end
  return M.open(M.search_url(query), opts or { mode = "current" })
end

function M.localhost(port, opts)
  port = port and vim.trim(port) or "3000"
  if port == "" then port = "3000" end
  local n = tonumber(port)
  if not n or n % 1 ~= 0 or n < 1 or n > 65535 then
    utils.notify("Invalid port: " .. tostring(port), vim.log.levels.ERROR, "Browser")
    return nil
  end
  return M.open("http://127.0.0.1:" .. tostring(n) .. "/", opts or { mode = "current" })
end

function M.active_buffer()
  local cur = vim.api.nvim_get_current_buf()
  if vim.b[cur].workspace_browser then return cur end
  if last_buffer and vim.api.nvim_buf_is_valid(last_buffer) and vim.b[last_buffer].workspace_browser then return last_buffer end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.b[buf].workspace_browser then return buf end
  end
  return nil
end

function M.close_buffer(buf)
  buf = buf or M.active_buffer()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    utils.notify("No browser buffer to close", vim.log.levels.INFO, "Browser")
    return
  end
  local text_state = text_buffers[buf]
  if text_state then
    text_state.closing = true
    if text_state.job then pcall(vim.fn.jobstop, text_state.job) end
    text_buffers[buf] = nil
  end
  local gui_state = gui_buffers[buf]
  if gui_state then
    local shoji = shoji_module
    if shoji then pcall(shoji.detach, buf) end
    gui_buffers[buf] = nil
  end
  if last_buffer == buf then last_buffer = nil end
  close_viewer_buffer(buf)
end

function M.close() M.close_buffer(M.active_buffer()) end

local function active_kind(buf)
  if text_buffers[buf] then return "text" end
  if gui_buffers[buf] or vim.bo[buf].filetype == "shoji" then return "gui" end
  return nil
end

function M.reload(buf)
  buf = buf or M.active_buffer()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then return utils.notify("No active browser buffer", vim.log.levels.WARN, "Browser") end
  if active_kind(buf) == "gui" then
    local shoji = shoji_module
    if shoji then shoji.send(buf, { cmd = "reload", wait = false }) end
    return
  end
  send_text_key(buf, "\018", false)
end

function M.back(buf)
  buf = buf or M.active_buffer()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then return utils.notify("No active browser buffer", vim.log.levels.WARN, "Browser") end
  if active_kind(buf) == "gui" then
    local shoji = shoji_module
    if shoji then shoji.send(buf, { cmd = "back", wait = false }) end
    return
  end
  send_text_key(buf, "\027[D", false)
end

function M.forward(buf)
  buf = buf or M.active_buffer()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then return utils.notify("No active browser buffer", vim.log.levels.WARN, "Browser") end
  if active_kind(buf) == "gui" then
    local shoji = shoji_module
    if shoji then shoji.send(buf, { cmd = "forward", wait = false }) end
    return
  end
  send_text_key(buf, "\027[C", false)
end

function M.external(target)
  local path_url
  if target and vim.trim(target) ~= "" then
    local entry = M.normalize(target)
    path_url = entry and entry.value or target
  else
    local buf = M.active_buffer()
    local state = buf and (text_buffers[buf] or gui_buffers[buf]) or nil
    if state then
      path_url = state.file or state.url
    else
      local value = vim.fn.input "Open externally: "
      if vim.trim(value) == "" then return end
      local entry, err = M.normalize(value)
      if not entry then return utils.notify(err, vim.log.levels.ERROR, "Browser") end
      path_url = entry.value
    end
  end
  utils.open_external(path_url, cfg().external)
end

function M.complete(arglead)
  local results, seen = {}, {}
  local function add(value)
    if value and value ~= "" and not seen[value] and vim.startswith(value, arglead or "") then
      seen[value] = true
      results[#results + 1] = value
    end
  end
  for _, value in ipairs(M.recent_urls()) do add(value) end
  for _, value in ipairs(vim.fn.getcompletion(arglead or "", "file")) do add(value) end
  return results
end

function M.setup()
  if did_setup then return end
  did_setup = true
  local group = vim.api.nvim_create_augroup("WorkspaceBrowser", { clear = true })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function()
      local buf = vim.api.nvim_get_current_buf()
      if vim.b[buf].workspace_browser then last_buffer = buf end
    end,
  })
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      for buf, state in pairs(text_buffers) do
        state.closing = true
        if state.job then pcall(vim.fn.jobstop, state.job) end
        text_buffers[buf] = nil
      end
      local shoji = shoji_module
      if shoji then
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == "shoji" then
            pcall(shoji.detach, buf)
          end
        end
        for buf in pairs(gui_buffers) do gui_buffers[buf] = nil end
      end
    end,
  })
end

return M
