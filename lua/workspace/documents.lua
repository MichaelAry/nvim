local utils = require "workspace.utils"

local M = {}
local uv = vim.uv or vim.loop

local did_setup = false
local inflight = {}

local OFFICE_FORMATS = { docx = "docx", odt = "odt", rtf = "rtf", epub = "epub" }
local TEXT_EXTS = { txt = true, csv = true, json = true, xml = true, yaml = true, yml = true }
local MARKDOWN_EXTS = { md = true, markdown = true, mdown = true, mkd = true }
local IMAGE_EXTS = {}
for _, ext in ipairs { "png", "jpg", "jpeg", "webp", "gif", "svg", "bmp", "tif", "tiff", "avif" } do IMAGE_EXTS[ext] = true end

local function cfg() return require("config").workspace.documents end

function M.ext(path)
  return (path:match "%.([^%.]+)$" or ""):lower()
end

function M.classify(path)
  local ext = M.ext(path)
  if ext == "pdf" then return "pdf" end
  if IMAGE_EXTS[ext] then return "image" end
  if MARKDOWN_EXTS[ext] then return "markdown" end
  if ext == "html" or ext == "htm" then return "html" end
  if OFFICE_FORMATS[ext] then return "office" end
  if TEXT_EXTS[ext] then return "text" end
  return "unknown"
end

local function office_format(path)
  return OFFICE_FORMATS[M.ext(path)]
end

local function pan_doc_cache(path)
  local dir = utils.cache_dir "documents"
  local format = office_format(path) or "doc"
  local key = table.concat({ path, utils.file_stamp(path), format }, "|")
  return dir, dir .. "/" .. utils.sha256(key) .. ".md"
end

function M.convert_async(path, callback)
  path = utils.expand_path(path)
  if not path or not utils.is_file(path) then
    callback(false, "file not found: " .. tostring(path))
    return
  end
  local format = office_format(path)
  if not format then
    callback(false, "unsupported office format")
    return
  end
  if not utils.executable "pandoc" then
    callback(false, "pandoc is not installed; use :DocumentExternal or install pandoc")
    return
  end
  local dir, output = pan_doc_cache(path)
  if utils.is_file(output) and (uv.fs_stat(output).size or 0) > 0 then
    callback(true, output)
    return
  end
  local key = path .. "|" .. utils.file_stamp(path) .. "|" .. format
  if inflight[key] then
    table.insert(inflight[key], callback)
    return
  end
  inflight[key] = { callback }
  local function finish(ok, value)
    local list = inflight[key]
    inflight[key] = nil
    for _, cb in ipairs(list or {}) do
      pcall(cb, ok, value)
    end
  end
  local args = {
    "pandoc",
    "--from",
    format,
    "--to",
    "gfm",
    "--wrap=none",
    path,
    "--output",
    output,
  }
  local ok, err = pcall(vim.system, args, { text = true }, function(result)
    vim.schedule(function()
      if result.code == 0 and utils.is_file(output) and (uv.fs_stat(output).size or 0) > 0 then
        utils.prune_dir(dir, cfg().cache_files or 100, (cfg().cache_limit_mb or 32) * 1024 * 1024)
        finish(true, output)
      else
        pcall(uv.fs_unlink, output)
        local stderr = vim.trim(result.stderr or "")
        if #stderr > 500 then stderr = stderr:sub(1, 500) .. " …" end
        finish(false, stderr ~= "" and stderr or "pandoc conversion failed")
      end
    end)
  end)
  if not ok then
    pcall(uv.fs_unlink, output)
    finish(false, "failed to start pandoc: " .. tostring(err))
  end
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

local function preview_maps(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  vim.keymap.set("n", "q", function()
    if vim.b[buf].workspace_preview_source then
      close_viewer_buffer(buf)
    else
      close_viewer_buffer(buf)
    end
  end, { buffer = buf, silent = true, desc = "Close document preview" })
  vim.keymap.set("n", "e", function()
    local source = vim.b[buf].workspace_preview_source
    if source then M.external(source) end
  end, { buffer = buf, silent = true, desc = "Open document externally" })
end

local function fill_office_buffer(buf, path)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  vim.bo[buf].modifiable = true
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "markdown"
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Converting " .. vim.fn.fnamemodify(path, ":t") .. " to a read-only preview…" })
  vim.bo[buf].modified = false
  vim.b[buf].workspace_preview_source = path
  vim.b[buf].workspace_preview_loading = true
  M.convert_async(path, function(ok, result)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(buf) then return end
      vim.b[buf].workspace_preview_loading = false
      vim.bo[buf].modifiable = true
      if ok then
        local lines = vim.fn.readfile(result)
        if #lines == 0 then lines = { "" } end
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.bo[buf].buftype = "nofile"
        vim.bo[buf].filetype = "markdown"
        vim.bo[buf].readonly = true
        vim.bo[buf].modifiable = false
        vim.bo[buf].modified = false
      else
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
          "# Document preview failed",
          "",
          "- File: `" .. path .. "`",
          "- Reason: " .. tostring(result),
          "",
          "Use :DocumentExternal to open with a system application, or press q to close.",
        })
        vim.bo[buf].buftype = "nofile"
        vim.bo[buf].readonly = true
        vim.bo[buf].modifiable = false
        vim.bo[buf].modified = false
        utils.notify("Document conversion failed: " .. tostring(result), vim.log.levels.ERROR, "Document")
      end
      preview_maps(buf)
      if ok then
        utils.notify("Read-only preview: " .. vim.fn.fnamemodify(path, ":t"), vim.log.levels.INFO, "Document")
      end
    end)
  end)
end

local function open_edit(path, mode)
  local escaped = vim.fn.fnameescape(path)
  local cmd
  if mode == "vsplit" then
    cmd = "hide vsplit " .. escaped
  elseif mode == "hsplit" or mode == "split" then
    cmd = "hide split " .. escaped
  elseif mode == "tab" then
    cmd = "tabedit " .. escaped
  else
    cmd = "hide edit " .. escaped
  end
  local ok, err = pcall(vim.cmd, cmd)
  if not ok then
    utils.notify("Failed to open file: " .. tostring(err), vim.log.levels.ERROR, "Document")
    return false
  end
  return true
end

local function open_resolved(path, mode, opts)
  opts = opts or {}
  mode = mode == "split" and "hsplit" or (mode or "current")
  local abs = utils.expand_path(path)
  if not abs or not utils.is_file(abs) then
    utils.notify("File not found: " .. tostring(path), vim.log.levels.ERROR, "Document")
    return
  end
  local kind = M.classify(abs)
  if kind == "pdf" then
    require("workspace.pdf").open(abs, mode)
  elseif kind == "image" then
    require("workspace.images").open(abs, mode)
  elseif kind == "office" then
    open_edit(abs, mode)
  elseif kind == "markdown" or kind == "html" or kind == "text" then
    open_edit(abs, mode)
  else
    if opts.offer_external == false then
      utils.notify("Unsupported file type. Use :DocumentExternal to open it.", vim.log.levels.WARN, "Document")
      return
    end
    vim.ui.select({ "Open with system application", "Cancel" }, {
      prompt = "Unsupported file type: " .. (M.ext(abs) ~= "" and M.ext(abs) or "unknown"),
    }, function(choice)
      if choice == "Open with system application" then M.external(abs) end
    end)
  end
end

function M.open(path, mode)
  if cfg().enabled == false then
    utils.notify("Document integration is disabled in config.workspace.documents.enabled", vim.log.levels.INFO, "Document")
    return
  end
  if not path or vim.trim(path) == "" then
    local dir = utils.expand_path(cfg().directory) or vim.fn.getcwd()
    utils.pick_file({ title = "Open document", cwd = dir, default = dir }, function(choice)
      if choice then open_resolved(choice, mode) end
    end)
    return
  end
  open_resolved(path, mode)
end

function M.preview(path, mode)
  if cfg().enabled == false then
    utils.notify("Document integration is disabled in config.workspace.documents.enabled", vim.log.levels.INFO, "Document")
    return
  end
  if not path or vim.trim(path) == "" then
    local dir = utils.expand_path(cfg().directory) or vim.fn.getcwd()
    utils.pick_file({ title = "Preview document", cwd = dir, default = dir }, function(choice)
      if choice then M.preview(choice, mode) end
    end)
    return
  end
  local abs = utils.expand_path(path)
  if not abs or not utils.is_file(abs) then
    utils.notify("File not found: " .. tostring(path), vim.log.levels.ERROR, "Document")
    return
  end
  local kind = M.classify(abs)
  if kind == "pdf" then
    require("workspace.pdf").open(abs, mode or "current")
  elseif kind == "image" then
    require("workspace.images").open(abs, mode or "current")
  elseif kind == "html" then
    require("workspace.browser").open(abs, { mode = mode or "current" })
  elseif kind == "office" then
    open_edit(abs, mode or "current")
  elseif kind == "markdown" or kind == "text" then
    local escaped = vim.fn.fnameescape(abs)
    local cmd
    if mode == "vsplit" then
      cmd = "hide vsplit " .. escaped
    elseif mode == "hsplit" or mode == "split" then
      cmd = "hide split " .. escaped
    elseif mode == "tab" then
      cmd = "tabedit " .. escaped
    else
      cmd = "hide view " .. escaped
    end
    local ok, err = pcall(vim.cmd, cmd)
    if not ok then
      -- fallback: edit and mark read-only
      open_edit(abs, mode)
    end
    vim.bo.readonly = true
    vim.bo.modifiable = false
  else
    utils.notify("No preview backend for ." .. M.ext(abs) .. "; use :DocumentExternal", vim.log.levels.WARN, "Document")
  end
end

function M.external(path)
  if not path or vim.trim(path) == "" then
    local name = vim.api.nvim_buf_get_name(vim.api.nvim_get_current_buf())
    if name ~= "" and utils.is_file(name) then path = name end
  end
  if not path or vim.trim(path) == "" then
    path = vim.fn.input("Document: ", (utils.expand_path(cfg().directory) or vim.fn.getcwd()) .. "/", "file")
  end
  local abs = utils.expand_path(path)
  if not abs or not utils.is_file(abs) then
    utils.notify("File not found: " .. tostring(path), vim.log.levels.ERROR, "Document")
    return
  end
  utils.open_external(abs, cfg().external)
end

local function decode_percent(value)
  return (value:gsub("%%(%x%x)", function(hex) return string.char(tonumber(hex, 16)) end))
end

local function trim_destination(dest)
  dest = vim.trim(dest or "")
  if dest:sub(1, 1) == "<" and dest:find(">", 1, true) then
    dest = dest:sub(2, dest:find(">", 1, true) - 1)
  else
    local first = dest:match "^(%S+)"
    if first then dest = first end
  end
  return decode_percent(dest)
end

local function find_vault_root(dir)
  local current = dir
  for _ = 1, 8 do
    if current == "" or current == "/" then break end
    if utils.is_dir(current .. "/.obsidian") then return current end
    local parent = vim.fs.dirname(current)
    if parent == current then break end
    current = parent
  end
  return nil
end

local function markdown_target_at_cursor()
  local line = vim.api.nvim_get_current_line()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local col = cursor[2] + 1
  -- Wiki links and embeds: [[target|alias]], ![[attachment.pdf]]
  local init = 1
  while true do
    local start, finish, capture = line:find("%[%[([^%]]+)%]%]", init)
    if not start then break end
    local range_start = start
    if start > 1 and line:sub(start - 1, start - 1) == "!" then range_start = start - 1 end
    if col >= range_start and col <= finish then
      local target = vim.trim(capture:match "^([^|]+)" or capture)
      return target
    end
    init = finish + 1
  end
  -- Inline markdown links and images: [text](destination "title")
  init = 1
  while true do
    local start, finish, _, capture = line:find("%[([^%]]*)%]%(([^%)]+)%)", init)
    if not start then break end
    local range_start = start
    if start > 1 and line:sub(start - 1, start - 1) == "!" then range_start = start - 1 end
    if col >= range_start and col <= finish then
      return trim_destination(capture)
    end
    init = finish + 1
  end
  return nil
end

local function find_local_target(target, base_dir)
  local candidates = {}
  if target:sub(1, 1) == "/" or target:sub(1, 1) == "~" then
    candidates[#candidates + 1] = utils.expand_path(target)
  else
    candidates[#candidates + 1] = utils.expand_path(base_dir .. "/" .. target)
    local vault = find_vault_root(base_dir)
    if vault then
      candidates[#candidates + 1] = utils.expand_path(vault .. "/" .. target)
    end
  end
  local has_ext = target:match "%.[%w]+$" ~= nil
  if not has_ext then
    local base = target
    for _, candidate in ipairs(vim.deepcopy(candidates)) do
      candidates[#candidates + 1] = candidate .. ".md"
      candidates[#candidates + 1] = candidate .. ".markdown"
      candidates[#candidates + 1] = candidate .. ".tex"
    end
    local vault = find_vault_root(base_dir)
    if vault then
      local names = { base .. ".md", base .. ".markdown", base }
      local ok, found = pcall(vim.fs.find, names, { path = vault, type = "file", limit = 1 })
      if ok and found then
        for _, path in ipairs(found) do candidates[#candidates + 1] = path end
      end
    end
  end
  for _, candidate in ipairs(candidates) do
    if candidate and utils.is_file(candidate) then return utils.expand_path(candidate) end
  end
  return nil
end

local function jump_heading(heading)
  local escaped = vim.fn.escape(heading, "\\/.*[]^$")
  local pattern = "^#\\+\\s*" .. escaped
  local current = vim.fn.line "."
  local found = vim.fn.search(pattern, "w")
  if found == 0 then
    vim.fn.cursor(current, 1)
    found = vim.fn.search(pattern, "w")
  end
  if found == 0 then
    utils.notify("Heading not found: " .. heading, vim.log.levels.WARN, "Document")
  end
end

function M.open_under_cursor()
  local ok_md = pcall(function()
    return vim.tbl_contains({ "markdown", "markdown.pandoc" }, vim.bo.filetype)
      or MARKDOWN_EXTS[M.ext(vim.api.nvim_buf_get_name(0))] == true
  end)
  local target
  if ok_md then target = markdown_target_at_cursor() end
  if not target or target == "" then
    target = utils.url_under_cursor()
  end
  if not target or target == "" then
    utils.notify("No link, URL or attachment under cursor", vim.log.levels.WARN, "Document")
    return
  end
  if target:match "^#" then
    return jump_heading(target:sub(2))
  end
  if target:lower():match "^mailto:" then
    return utils.open_external(target)
  end
  if target:lower():match "^file://" then
    local fok, fpath = pcall(vim.uri_to_fname, target)
    if fok and fpath and utils.is_file(fpath) then
      return open_resolved(fpath, "current")
    end
  end
  if target:match "^%a[%w+.-]*://" then
    return require("workspace.browser").open(target, { mode = "vsplit" })
  end
  local base_dir = vim.fn.expand("%:p:h")
  if base_dir == "" then base_dir = vim.fn.getcwd() end
  local file_target = target
  local anchor = file_target:match "#(.+)$"
  file_target = file_target:gsub("#.*$", "")
  if file_target == "" and anchor then return jump_heading(anchor) end
  local resolved = find_local_target(file_target, base_dir)
  if not resolved then
    utils.notify("Link target not found: " .. tostring(target), vim.log.levels.WARN, "Document")
    return
  end
  local kind = M.classify(resolved)
  if kind == "pdf" then
    require("workspace.pdf").open(resolved, "vsplit")
  elseif kind == "image" then
    require("workspace.images").open(resolved, "vsplit")
  elseif kind == "markdown" then
    open_edit(resolved, "current")
    if anchor then jump_heading(anchor) end
  elseif kind == "office" then
    open_resolved(resolved, "vsplit")
  else
    open_edit(resolved, "current")
  end
end

local OFFICE_PATTERNS = {
  "*.docx", "*.DOCX", "*.odt", "*.ODT", "*.rtf", "*.RTF", "*.epub", "*.EPUB",
}

function M.setup()
  if did_setup then return end
  did_setup = true
  local group = vim.api.nvim_create_augroup("WorkspaceDocuments", { clear = true })
  vim.api.nvim_create_autocmd("BufReadCmd", {
    group = group,
    pattern = OFFICE_PATTERNS,
    callback = function(ev)
      local path = vim.api.nvim_buf_get_name(ev.buf)
      if path == "" then return end
      fill_office_buffer(ev.buf, vim.fn.fnamemodify(path, ":p"))
    end,
  })
end

return M
