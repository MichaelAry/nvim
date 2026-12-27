local utils = require "workspace.utils"

local M = {}

local did_setup = false
local placements = {}
local zoom_levels = {}

local FORMATS = { "png", "jpg", "jpeg", "webp", "gif", "svg", "bmp", "tif", "tiff", "avif" }
local FORMAT_SET = {}
for _, ext in ipairs(FORMATS) do FORMAT_SET[ext] = true end

local function cfg() return require("config").workspace.images end

function M.is_image(path)
  if not path then return false end
  local ext = path:match "%.([^%.]+)$"
  return ext ~= nil and FORMAT_SET[ext:lower()] == true
end

function M.formats() return FORMATS end


local remote_notified = false

--- Resolve image sources for Markdown documents; block automatic remote downloads by default.
function M.resolve(_, src)
  if not src or src == "" then return nil end
  local lower = src:lower()
  if lower:match "^data:" or lower:match "^file://" then return nil end
  if not lower:match "^[%a][%w+.-]*://" then return nil end
  local allow = cfg() and cfg().allow_remote == true
  if allow then return nil end
  local path = vim.fn.stdpath "cache" .. "/workspace/remote-images-disabled.png"
  if not utils.is_file(path) then
    local uv = vim.uv or vim.loop
    utils.ensure_dir(vim.fn.fnamemodify(path, ":h"))
    local png = ""
    if vim.base64 and vim.base64.decode then
      png = vim.base64.decode "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
    end
    local fd = uv.fs_open(path, "w", 420)
    if fd then
      uv.fs_write(fd, png, 0)
      uv.fs_close(fd)
    end
  end
  if not remote_notified then
    remote_notified = true
    utils.notify(
      "Remote images in documents are blocked by default (set config.workspace.images.allow_remote = true to enable)",
      vim.log.levels.INFO,
      "Images"
    )
  end
  return path
end

local function ensure_hook()
  local ok, placement = pcall(require, "snacks.image.placement")
  if not ok or placement.__workspace_hook then return ok end
  local orig_new = placement.new
  placement.new = function(buf, src, opts)
    local pl = orig_new(buf, src, opts)
    if pl then placements[buf] = pl end
    return pl
  end
  placement.__workspace_hook = true
  return true
end

local function apply_zoom(buf)
  local pl = placements[buf]
  if not pl then return end
  local factor = zoom_levels[buf] or 1
  if factor == 1 then
    pl.opts.width = nil
    pl.opts.height = nil
  else
    local wins = pl:wins()
    local win = wins[1] or vim.api.nvim_get_current_win()
    local w = vim.api.nvim_win_get_width(win)
    local h = vim.api.nvim_win_get_height(win)
    pl.opts.width = math.max(10, math.floor(w * factor))
    pl.opts.height = math.max(4, math.floor(h * factor))
  end
  pcall(function() pl:update() end)
end

function M.zoom(buf, delta)
  buf = buf or vim.api.nvim_get_current_buf()
  local level = math.max(0.25, math.min(5, (zoom_levels[buf] or 1) + delta))
  zoom_levels[buf] = level
  apply_zoom(buf)
end

function M.zoom_in(buf) M.zoom(buf, 0.15) end
function M.zoom_out(buf) M.zoom(buf, -0.15) end

function M.zoom_reset(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  zoom_levels[buf] = 1
  apply_zoom(buf)
end

function M.close_buffer(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then return end
  local ok, placement = pcall(require, "snacks.image.placement")
  if ok then pcall(placement.clean, buf) end
  placements[buf] = nil
  zoom_levels[buf] = nil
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

function M.close(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  M.close_buffer(buf)
end

function M.apply_keymaps(buf)
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then return end
  local function map(lhs, fn, desc)
    vim.keymap.set("n", lhs, fn, { buffer = buf, silent = true, desc = desc })
  end
  map("+", function() M.zoom_in(buf) end, "Image: zoom in")
  map("-", function() M.zoom_out(buf) end, "Image: zoom out")
  map("=", function() M.zoom_reset(buf) end, "Image: fit to window")
  map("q", function() M.close_buffer(buf) end, "Image: close viewer")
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

function M.open(path, mode)
  if cfg().enabled == false then
    utils.notify("Image viewer is disabled in config.workspace.images.enabled", vim.log.levels.INFO, "Image")
    return
  end
  if not path or vim.trim(path) == "" then
    local input = vim.fn.input("Image file: ", (utils.expand_path(require("config").workspace.documents.directory) or vim.fn.getcwd()) .. "/", "file")
    if type(input) ~= "string" or vim.trim(input) == "" then return end
    path = input
  end
  local abs = utils.expand_path(path)
  if not abs or not utils.is_file(abs) then
    utils.notify("Image file not found: " .. tostring(path), vim.log.levels.ERROR, "Image")
    return
  end
  if not M.is_image(abs) then
    utils.notify("Unsupported image format: " .. vim.fn.fnamemodify(abs, ":e"), vim.log.levels.WARN, "Image")
    return
  end
  ensure_hook()
  mode = mode or "current"
  if mode == "split" then mode = "hsplit" end
  -- Reuse the same window initially; opening with :edit triggers Snacks' BufReadCmd.
  if mode == "vsplit" then
    vim.cmd "vsplit"
  elseif mode == "hsplit" then
    vim.cmd "split"
  elseif mode == "tab" then
    vim.cmd "tabnew"
  end
  local ok, err = pcall(vim.cmd, "hide edit " .. vim.fn.fnameescape(abs))
  if not ok then
    utils.notify("Failed to open image: " .. tostring(err), vim.log.levels.ERROR, "Image")
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  zoom_levels[buf] = zoom_levels[buf] or 1
  vim.schedule(function()
    if vim.api.nvim_buf_is_valid(buf) then M.apply_keymaps(buf) end
  end)
end

function M.external(path)
  if not path or vim.trim(path) == "" then
    local buf = vim.api.nvim_get_current_buf()
    local name = vim.api.nvim_buf_get_name(buf)
    if M.is_image(name) then path = name end
  end
  if not path or vim.trim(path) == "" then
    path = vim.fn.input("Image file: ", (utils.expand_path(require("config").workspace.documents.directory) or vim.fn.getcwd()) .. "/", "file")
  end
  path = utils.expand_path(path)
  if not path or not utils.is_file(path) then
    utils.notify("Image file not found", vim.log.levels.ERROR, "Image")
    return
  end
  utils.open_external(path, cfg().external)
end

function M.setup()
  if did_setup then return end
  did_setup = true
  ensure_hook()
  local group = vim.api.nvim_create_augroup("WorkspaceImages", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "image",
    callback = function(ev)
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) then M.apply_keymaps(ev.buf) end
      end)
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(ev)
      placements[ev.buf] = nil
      zoom_levels[ev.buf] = nil
    end,
  })
end

return M
