local utils = require "workspace.utils"

local M = {}
local did_setup = false

local function cfg() return require("config").workspace.latex end

function M.pdf_path(tex)
  if not tex or tex == "" then return nil end
  local abs = utils.expand_path(tex)
  if not abs then return nil end
  return (abs:gsub("%.[^%./]+$", "")) .. ".pdf"
end

function M.output_pdf(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local name = vim.api.nvim_buf_get_name(buf)
  if not name or name == "" then return nil end
  local ok, vt = pcall(function() return vim.b[buf].vimtex end)
  if ok and type(vt) == "table" then
    local info = vt.compiler and vt.compiler.file_info
    if type(info) == "table" and info.root and info.target_name then
      local out_dir = vt.compiler.out_dir
      local dir = info.root
      if type(out_dir) == "string" and out_dir ~= "" then
        dir = out_dir:sub(1, 1) == "/" and out_dir or (info.root .. "/" .. out_dir)
      end
      return dir .. "/" .. info.target_name .. ".pdf"
    end
    if type(vt.root) == "string" and type(vt.name) == "string" and vt.root ~= "" and vt.name ~= "" then
      return vt.root .. "/" .. vt.name .. ".pdf"
    end
  end
  return M.pdf_path(name)
end

--- Open a PDF in a window already reserved by a layout placeholder.
local function fill_placeholder(pdf)
  local pdf_mod = require "workspace.pdf"
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      local okv, target = pcall(vim.api.nvim_win_get_var, win, "workspace_pdf_target")
      if okv and target and target == pdf then
        pcall(vim.api.nvim_win_del_var, win, "workspace_pdf_target")
        local ok = pcall(vim.api.nvim_win_call, win, function()
          pdf_mod.open(pdf, "current")
        end)
        if ok then return true end
      end
    end
  end
  return false
end

function M.on_compile_success(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local pdf = M.output_pdf(buf)
  if not pdf or not utils.is_file(pdf) then return end
  local pdf_mod = require "workspace.pdf"
  if not pdf_mod.refresh_file(pdf, { focus = false }) then
    if not fill_placeholder(pdf) and cfg().auto_preview ~= false then
      pdf_mod.open(pdf, "vsplit")
    end
  end
end

function M.setup()
  if did_setup then return end
  did_setup = true
  local group = vim.api.nvim_create_augroup("WorkspaceLatex", { clear = true })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "VimtexEventCompileSuccess",
    callback = function(ev)
      local buf = ev.buf
      vim.schedule(function()
        if not buf or buf == 0 or vim.api.nvim_buf_is_valid(buf) then
          M.on_compile_success(buf)
        end
      end)
    end,
  })
end

return M
