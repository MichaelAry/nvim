local utils = require "workspace.utils"

local M = {}

local function cfg() return require("config").workspace end

local function docs_dir()
  local path = utils.expand_path(cfg().documents.directory)
  if path and utils.is_dir(path) then return path end
  return vim.fn.getcwd()
end

local function layout_cfg()
  local layouts = cfg().layouts or {}
  return {
    direction = layouts.split_direction or "vertical",
    ratio = math.max(0.2, math.min(0.8, tonumber(layouts.split_ratio) or 0.5)),
    terminal_height = math.max(4, math.floor(tonumber(layouts.terminal_height) or 12)),
  }
end

--- Create a secondary split after `left` respecting configured orientation and size.
local function secondary_split(left)
  local lcfg = layout_cfg()
  if vim.api.nvim_win_is_valid(left) then vim.api.nvim_set_current_win(left) end
  if lcfg.direction == "horizontal" then
    vim.cmd("belowright split")
  else
    vim.cmd("rightbelow vsplit")
  end
  local secondary = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_is_valid(left) then
    local cols = vim.o.columns
    local lines = vim.o.lines
    if lcfg.direction == "horizontal" then
      local target = math.max(4, math.floor(lines * lcfg.ratio) - 2)
      pcall(vim.api.nvim_win_set_height, left, target)
    else
      local target = math.max(10, math.floor(cols * lcfg.ratio) - 1)
      pcall(vim.api.nvim_win_set_width, left, target)
    end
  end
  return secondary
end

local function close_placeholder(buf)
  if vim.api.nvim_buf_is_valid(buf) then pcall(vim.api.nvim_buf_delete, buf, { force = true }) end
end

local function open_notes(path)
  local ok, err = pcall(vim.cmd, "hide edit " .. vim.fn.fnameescape(path))
  if not ok then
    utils.notify("Could not open file: " .. tostring(err), vim.log.levels.ERROR, "Workspace")
    return false
  end
  return true
end

local function open_pdf_placeholder(pdf)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
    "# PDF preview",
    "",
    "- Target: `" .. pdf .. "`",
    "- Compile the LaTeX source with `:VimtexCompile` (or `,ll`).",
    "- After a successful build the PDF opens in this window automatically.",
    "- Press `q` to close this placeholder.",
  })
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "markdown"
  vim.api.nvim_win_set_buf(0, buf)
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_var(win, "workspace_pdf_target", pdf)
  vim.keymap.set("n", "q", function() close_placeholder(buf) end, { buffer = buf, silent = true, desc = "Close PDF placeholder" })
end

local function start_native_terminal(cwd)
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(win, buf)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  local shell = vim.o.shell ~= "" and vim.o.shell or (utils.executable "bash" and "bash" or "sh")
  local job = vim.fn.jobstart({ shell }, {
    term = true,
    cwd = cwd,
    on_exit = function(job_id)
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) and vim.b[buf].workspace_terminal_job == job_id then
          vim.b[buf].workspace_terminal_job = nil
        end
      end)
    end,
  })
  if job > 0 then
    vim.b[buf].workspace_terminal_job = job
    vim.api.nvim_create_autocmd("BufWipeout", {
      buffer = buf,
      once = true,
      callback = function()
        local j = vim.b[buf].workspace_terminal_job
        if j then pcall(vim.fn.jobstop, j) end
      end,
    })
  else
    utils.notify("Failed to start terminal shell", vim.log.levels.WARN, "Workspace")
  end
  return buf
end

--- :StudyWorkspace [notes] [pdf] — notes on the left, PDF on the right in a new tab.
function M.study(notes, pdf)
  local function build(note_path, pdf_path)
    local n = utils.expand_path(note_path)
    local p = utils.expand_path(pdf_path)
    if not n or not utils.is_file(n) then
      utils.notify("Notes file not found: " .. tostring(note_path), vim.log.levels.ERROR, "StudyWorkspace")
      return
    end
    local valid, reason = require("workspace.pdf").validate_pdf(p or "")
    if not valid then
      utils.notify("PDF is not valid: " .. tostring(reason), vim.log.levels.ERROR, "StudyWorkspace")
      return
    end
    vim.cmd "tabnew"
    if not open_notes(n) then return end
    local left = vim.api.nvim_get_current_win()
    secondary_split(left)
    require("workspace.pdf").open(p, "current")
    if vim.api.nvim_win_is_valid(left) then vim.api.nvim_set_current_win(left) end
  end

  local function pick_pdf(n)
    utils.pick_file({ title = "Select PDF document", cwd = docs_dir, default = docs_dir() .. "/" }, function(p)
      if p then build(n, p) end
    end)
  end

  if notes and vim.trim(notes) ~= "" then
    if pdf and vim.trim(pdf) ~= "" then
      build(notes, pdf)
    else
      pick_pdf(notes)
    end
    return
  end
  utils.pick_file({ title = "Select notes file", cwd = docs_dir, default = docs_dir() .. "/" }, function(n)
    if not n then return end
    if pdf and vim.trim(pdf) ~= "" then
      build(n, pdf)
    else
      pick_pdf(n)
    end
  end)
end

--- :ResearchWorkspace [notes] [url] — notes on the left, browser on the right.
function M.research(notes, url)
  local function build(note_path, raw_url)
    local n = utils.expand_path(note_path)
    if not n or not utils.is_file(n) then
      utils.notify("Notes file not found: " .. tostring(note_path), vim.log.levels.ERROR, "ResearchWorkspace")
      return
    end
    local entry, err = require("workspace.browser").normalize(raw_url)
    if not entry then
      utils.notify(tostring(err), vim.log.levels.ERROR, "ResearchWorkspace")
      return
    end
    vim.cmd "tabnew"
    if not open_notes(n) then return end
    local left = vim.api.nvim_get_current_win()
    secondary_split(left)
    require("workspace.browser").open(raw_url, { mode = "current" })
    if vim.api.nvim_win_is_valid(left) then vim.api.nvim_set_current_win(left) end
  end

  local function ask_url(n)
    local default = cfg().browser.home or "https://duckduckgo.com/"
    local value = vim.fn.input("URL: ", default)
    if type(value) ~= "string" or vim.trim(value) == "" then return end
    build(n, value)
  end

  if notes and vim.trim(notes) ~= "" then
    if url and vim.trim(url) ~= "" then
      build(notes, url)
    else
      ask_url(notes)
    end
    return
  end
  utils.pick_file({ title = "Select notes file", cwd = docs_dir, default = docs_dir() .. "/" }, function(n)
    if not n then return end
    if url and vim.trim(url) ~= "" then
      build(n, url)
    else
      ask_url(n)
    end
  end)
end

--- :DevWorkspace [source] [url] — source, browser preview and terminal.
function M.dev(source, url)
  local function build(src_path, raw_url)
    local s = utils.expand_path(src_path)
    if not s or not utils.is_file(s) then
      utils.notify("Source file not found: " .. tostring(src_path), vim.log.levels.ERROR, "DevWorkspace")
      return
    end
    local entry, err = require("workspace.browser").normalize(raw_url)
    if not entry then
      utils.notify(tostring(err), vim.log.levels.ERROR, "DevWorkspace")
      return
    end
    vim.cmd "tabnew"
    if not open_notes(s) then return end
    local source_win = vim.api.nvim_get_current_win()
    local cwd = vim.fs.dirname(s) or vim.fn.getcwd()
    -- Terminal at the bottom, then the browser beside the source in the top row.
    local lcfg = layout_cfg()
    vim.cmd(("botright %dsplit"):format(lcfg.terminal_height))
    start_native_terminal(cwd)
    if vim.api.nvim_win_is_valid(source_win) then vim.api.nvim_set_current_win(source_win) end
    local browser_win = secondary_split(source_win)
    require("workspace.browser").open(raw_url, { mode = "current" })
    if vim.api.nvim_win_is_valid(source_win) then vim.api.nvim_set_current_win(source_win) end
  end

  local function ask_url(s)
    local default = cfg().layouts.dev_url or "http://127.0.0.1:3000"
    local value = vim.fn.input("Preview URL: ", default)
    if type(value) ~= "string" then return end
    value = vim.trim(value)
    if value == "" then value = default end
    build(s, value)
  end

  if source and vim.trim(source) ~= "" then
    if url and vim.trim(url) ~= "" then
      build(source, url)
    else
      ask_url(source)
    end
    return
  end
  utils.pick_file({ title = "Select source file", cwd = vim.fn.getcwd(), default = vim.fn.getcwd() .. "/" }, function(s)
    if not s then return end
    if url and vim.trim(url) ~= "" then
      build(s, url)
    else
      ask_url(s)
    end
  end)
end

--- :LatexWorkspace [tex] — LaTeX source on the left, compiled PDF preview on the right.
function M.latex(tex)
  local function build(tex_path)
    local t = utils.expand_path(tex_path)
    if not t or not utils.is_file(t) then
      utils.notify("LaTeX source not found: " .. tostring(tex_path), vim.log.levels.ERROR, "LatexWorkspace")
      return
    end
    local pdf = require("workspace.latex").pdf_path(t)
    vim.cmd "tabnew"
    if not open_notes(t) then return end
    local left = vim.api.nvim_get_current_win()
    secondary_split(left)
    if pdf and utils.is_file(pdf) and require("workspace.pdf").validate_pdf(pdf) then
      require("workspace.pdf").open(pdf, "current")
    else
      open_pdf_placeholder(pdf or (t:gsub("%.[^%./]+$", "") .. ".pdf"))
    end
    if vim.api.nvim_win_is_valid(left) then vim.api.nvim_set_current_win(left) end
  end

  if tex and vim.trim(tex) ~= "" then
    build(tex)
    return
  end
  local current = vim.api.nvim_buf_get_name(0)
  local cwd = current ~= "" and vim.fs.dirname(current) or docs_dir()
  utils.pick_file({ title = "Select LaTeX source", cwd = cwd, default = cwd .. "/" }, function(choice)
    if choice then build(choice) end
  end)
end

return M
