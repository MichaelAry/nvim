local utils = require "workspace.utils"

local M = {}
local uv = vim.uv or vim.loop

local did_setup = false
local configured = false
local state_instance = nil
local render_gen = {}
local valid_cache = {}
local inflight = {}
local last_pdf_buffer = nil

local function cfg() return require("config").workspace.pdf end

local function read_header(path)
  local fd = uv.fs_open(path, "r", 438)
  if not fd then return nil end
  local data = uv.fs_read(fd, 1024, 0)
  uv.fs_close(fd)
  return data
end

function M.validate_pdf(path)
  if not path or path == "" then return false, "empty path" end
  if not utils.is_file(path) then return false, "file not found: " .. tostring(path) end
  local stamp = utils.file_stamp(path)
  local cached = valid_cache[path]
  if cached and cached.stamp == stamp then return cached.ok, cached.reason end
  local header = read_header(path)
  if not header or not header:find("%PDF-", 1, true) then
    cached = { stamp = stamp, ok = false, reason = "not a PDF file (missing %PDF- header)" }
  elseif not utils.executable "pdfinfo" then
    cached = { stamp = stamp, ok = true }
  else
    local ok, result = pcall(vim.system, { "pdfinfo", path }, { text = true, timeout = 5000 })
    if not ok or not result then
      cached = { stamp = stamp, ok = false, reason = "failed to run pdfinfo" }
    else
      local out = result:wait()
      if out.code == 0 and tostring(out.stdout or ""):match "Pages:%s+%d+" then
        cached = { stamp = stamp, ok = true }
      else
        cached = { stamp = stamp, ok = false, reason = "malformed PDF (pdfinfo could not read it)" }
      end
    end
  end
  valid_cache[path] = cached
  return cached.ok, cached.reason
end

local function page_cache_path(filepath, page_number, mode, dpi)
  local dir = utils.cache_dir "pdf"
  local key = table.concat({
    filepath,
    utils.file_stamp(filepath),
    tostring(page_number),
    tostring(mode),
    tostring(dpi),
  }, "|")
  return dir .. "/" .. utils.sha256(key) .. ".png"
end

local RenderPage = {}
RenderPage.__index = RenderPage

local function new_page(book, page_number, opts)
  return setmetatable({
    book = book,
    filepath = book.filepath,
    page_number = page_number,
    mode = opts.mode or 0,
  }, RenderPage)
end

local function display_image(buf, png, book)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  local ok, Snacks = pcall(require, "snacks")
  if not ok then
    utils.notify("Snacks image renderer is unavailable", vim.log.levels.ERROR, "PDF")
    return
  end
  local placement = Snacks.image.placement
  pcall(placement.clean, buf)
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "" })
  vim.bo[buf].modified = false
  local opts = {
    auto_resize = true,
    on_update_pre = function(pl)
      local win = (pl:wins())[1]
      if not (win and vim.api.nvim_win_is_valid(win)) then return end
      local w = math.max(10, vim.api.nvim_win_get_width(win) - 1)
      local h = math.max(4, vim.api.nvim_win_get_height(win) - 1)
      local fit = book and book._workspace_fit or "window"
      if fit == "width" then
        pl.opts.width = w
        pl.opts.height = 500
      elseif fit == "scale" then
        pl.opts.width = w
        pl.opts.height = math.max(4, math.floor(h * (book.scale or 60) / 60))
      else
        pl.opts.width = nil
        pl.opts.height = nil
      end
    end,
  }
  local pl = placement.new(buf, png, opts)
  vim.bo[buf].modifiable = false
  vim.bo[buf].modified = false
  vim.b[buf].workspace_pdf_error = false
  return pl
end

local function show_loading(buf, page_number)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Loading PDF page " .. tostring(page_number) .. " …" })
  vim.bo[buf].modified = false
  vim.bo[buf].modifiable = false
end

local function render_done(buf, page, final_path)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if render_gen[buf] ~= page.generation then return end
  if page.book.current_page_number ~= page.page_number then return end
  if state_instance and state_instance.opts and state_instance.opts.mode ~= page.mode then return end
  display_image(buf, final_path, page.book)
  pcall(utils.prune_dir, vim.fn.fnamemodify(final_path, ":h"), cfg().cache_pages or 200, (cfg().cache_limit_mb or 256) * 1024 * 1024)
end

local function render_fail(buf, page, message)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if render_gen[buf] ~= page.generation then return end
  if not vim.b[buf].workspace_pdf_error then
    utils.notify("PDF render failed: " .. tostring(message), vim.log.levels.ERROR, "PDF")
  end
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
    "# PDF rendering failed",
    "",
    "- Page: " .. tostring(page.page_number),
    "- Reason: " .. tostring(message),
    "",
    "Press q to close.",
  })
  vim.bo[buf].modified = false
  vim.bo[buf].modifiable = false
  vim.b[buf].workspace_pdf_error = true
  M.apply_keymaps(buf)
end

local function render_pdf_to_png(page, final_path, callback)
  local dpi = tonumber(cfg().render_quality) or 150
  local dark = page.mode == 1
  local function file_ok(file)
    local st = uv.fs_stat(file)
    return st ~= nil and (st.size or 0) > 0
  end
  if file_ok(final_path) then
    callback(true, final_path)
    return
  end
  local key = final_path .. "|" .. tostring(page.page_number) .. "|" .. tostring(dark)
  if inflight[key] then
    table.insert(inflight[key], callback)
    return
  end
  inflight[key] = { callback }
  local function finish(ok, value)
    local waiters = inflight[key]
    inflight[key] = nil
    for _, cb in ipairs(waiters or {}) do
      pcall(cb, ok, value)
    end
  end
  local run_magick
  run_magick = function(reason)
    local magick = utils.executable "magick" and "magick" or (utils.executable "convert" and "convert" or nil)
    if not magick then
      return finish(false, tostring(reason or "no PDF renderer available"))
    end
    local input = string.format("%s[%d]", page.filepath, page.page_number - 1)
    local args = { magick, "-density", tostring(dpi), input, "-alpha", "remove" }
    if dark then vim.list_extend(args, { "-colorspace", "Gray", "-negate" }) end
    args[#args + 1] = final_path
    local ok = pcall(vim.system, args, { text = true }, function(result)
      vim.schedule(function()
        if result.code == 0 and file_ok(final_path) then
          finish(true, final_path)
        else
          finish(false, result.stderr or reason or "ImageMagick failed to render PDF")
        end
      end)
    end)
    if not ok then finish(false, "failed to start " .. magick) end
  end
  local function run_pdftoppm()
    if not utils.executable "pdftoppm" then return run_magick "pdftoppm is not installed" end
    local base = final_path:gsub("%.png$", "")
    local out_png = dark and (base .. ".light.png") or final_path
    local out_prefix = dark and (base .. ".light") or base
    local light_path = out_png
    local args = {
      "pdftoppm",
      "-f",
      tostring(page.page_number),
      "-l",
      tostring(page.page_number),
      "-r",
      tostring(dpi),
      "-png",
      "-singlefile",
      page.filepath,
      out_prefix,
    }
    local ok = pcall(vim.system, args, { text = true }, function(result)
      vim.schedule(function()
        if result.code ~= 0 or not file_ok(out_png) then
          if dark then pcall(uv.fs_unlink, light_path) end
          return run_magick(result.stderr or "pdftoppm failed")
        end
        if not dark then return finish(true, final_path) end
        if not utils.executable "magick" then
          pcall(uv.fs_unlink, light_path)
          return finish(false, "ImageMagick (magick) is required for PDF dark mode")
        end
        local mok = pcall(vim.system, { "magick", light_path, "-colorspace", "Gray", "-negate", final_path }, { text = true }, function(mres)
          vim.schedule(function()
            pcall(uv.fs_unlink, light_path)
            if mres.code == 0 and file_ok(final_path) then
              finish(true, final_path)
            else
              finish(false, mres.stderr or "ImageMagick dark conversion failed")
            end
          end)
        end)
        if not mok then
          pcall(uv.fs_unlink, light_path)
          finish(false, "failed to start ImageMagick")
        end
      end)
    end)
    if not ok then finish(false, "failed to start pdftoppm") end
  end
  run_pdftoppm()
end

function RenderPage:render(buffer, scale)
  local dpi = tonumber(cfg().render_quality) or 150
  self.dpi = dpi
  render_gen[buffer] = (render_gen[buffer] or 0) + 1
  self.generation = render_gen[buffer]
  local final_path = page_cache_path(self.filepath, self.page_number, self.mode, dpi)
  if not (utils.is_file(final_path) and (uv.fs_stat(final_path).size or 0) > 0) then
    show_loading(buffer, self.page_number)
  end
  render_pdf_to_png(self, final_path, function(ok, value)
    vim.schedule(function()
      if ok then
        render_done(buffer, self, value)
      else
        render_fail(buffer, self, value)
      end
    end)
  end)
end

local function show_error_buffer(buf, path, reason)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  vim.bo[buf].modifiable = true
  vim.bo[buf].buftype = "nowrite"
  vim.bo[buf].swapfile = false
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
    "# PDF could not be opened",
    "",
    "- File: `" .. path .. "`",
    "- Reason: " .. tostring(reason),
    "",
    "Press q to close this buffer.",
  })
  vim.bo[buf].modifiable = false
  vim.bo[buf].modified = false
  vim.b[buf].workspace_pdf_error = true
  pcall(M.apply_keymaps, buf)
end

function M.configure()
  if configured then return end
  configured = true
  local pdf_utils = require "pdfreader.utils"
  local State = require "pdfreader.state"
  local Book = require "pdfreader.book"
  local Bookmark = require "pdfreader.bookmarks"

  local orig_convert = pdf_utils.convert_pdf_to_png
  pdf_utils.convert_pdf_to_png = function(input, output, options)
    options = options or { mode = 0 }
    -- Book cover previews are not needed by the integrated viewer; skip their synchronous render.
    if output:find("/pdfreader/covers/books/", 1, true) then
      return output
    end
    local path, index = input:match "^(.*)%[(%d+)%]$"
    local page_number = tonumber(index or "0") + 1
    if not path then path = input end
    local dpi = tonumber(cfg().render_quality) or 150
    local mode = options.mode or 0
    local ok_file = function(file)
      local st = uv.fs_stat(file)
      return st ~= nil and st.type == "file" and (st.size or 0) > 0
    end
    vim.fn.mkdir(vim.fn.fnamemodify(output, ":h"), "p")
    local success = false
    if utils.executable "pdftoppm" and utils.is_file(path) then
      local prefix = output:gsub("%.png$", "")
      local args = {
        "pdftoppm",
        "-f",
        tostring(page_number),
        "-l",
        tostring(page_number),
        "-r",
        tostring(dpi),
        "-png",
        "-singlefile",
        path,
        prefix,
      }
      local result = vim.system(args, { text = true }):wait()
      success = result.code == 0 and ok_file(output)
    end
    if success and mode == 1 then
      if utils.executable "magick" then
        local tmp = output .. ".dark.png"
        local result = vim.system({ "magick", output, "-colorspace", "Gray", "-negate", tmp }, { text = true }):wait()
        if result.code == 0 and ok_file(tmp) then
          success = uv.fs_rename(tmp, output) == true
        else
          success = false
          pcall(uv.fs_unlink, tmp)
        end
      else
        success = false
      end
    end
    if not success then
      local magick = utils.executable "magick" and "magick" or (utils.executable "convert" and "convert" or nil)
      if magick then
        local args = { magick, "-density", tostring(dpi), input, "-alpha", "remove" }
        if mode == 1 then vim.list_extend(args, { "-colorspace", "Gray", "-negate" }) end
        args[#args + 1] = output
        local result = vim.system(args, { text = true }):wait()
        success = result.code == 0 and ok_file(output)
      end
    end
    if not success then
      utils.notify("PDF conversion failed for " .. vim.fn.fnamemodify(path, ":t"), vim.log.levels.ERROR, "PDF")
    end
    return output
  end

  local orig_new = State.new
  State.new = function(opts)
    local instance = orig_new(opts)
    state_instance = instance
    return instance
  end

  local orig_load = State.load
  function State:load()
    orig_load(self)
    for _, book in pairs(self.books or {}) do
      setmetatable(book, Book)
      book.pages = {}
      book.bookmarks = book.bookmarks or {}
      for key, bookmark in pairs(book.bookmarks) do
        book.bookmarks[key] = setmetatable(bookmark, Bookmark)
      end
    end
  end

  function State:get_book_from_buffer_var(buffer)
    local path
    local ok, from_var = pcall(Book.get_book_filepath_from_buf_var, buffer)
    if ok and from_var then
      path = from_var
    else
      local name = vim.api.nvim_buf_get_name(buffer)
      if name ~= "" then path = vim.fn.fnamemodify(name, ":p") end
    end
    if not path or path == "" then return nil end
    if path:lower():match "%.pdf$" then
      local valid, reason = M.validate_pdf(path)
      if not valid then
        show_error_buffer(buffer, path, reason)
        return nil
      end
      vim.b[buffer].workspace_pdf_error = false
    end
    local book = self:get_or_create_book(path)
    if book then pcall(book.save_to_buf_var, book, buffer) end
    return book
  end

  local orig_get_page = Book.get_page
  function Book:get_page(page_number, opts)
    if opts and opts.mode == pdf_utils.VIEW_MODES.text then
      return orig_get_page(self, page_number, opts)
    end
    return new_page(self, page_number, opts or {})
  end
end

local function ensure_loaded()
  if state_instance then return end
  local ok, lazy = pcall(require, "lazy")
  if ok and lazy and lazy.load then
    pcall(lazy.load, { plugins = { "pdfreader.nvim" } })
  end
end

local function state()
  ensure_loaded()
  return state_instance
end

function M.save_state()
  if not state_instance or cfg().remember_position == false then return end
  pcall(state_instance.dump, state_instance)
end

local function book_for(buf)
  local st = state()
  if not st then return nil end
  local ok, book = pcall(st.get_book_from_buffer_var, st, buf)
  if ok and book and type(book) == "table" then return book end
  return nil
end

function M.resolve_buffer(buf)
  if buf and vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_get_name(buf):lower():match "%.pdf$" then return buf end
  local cur = vim.api.nvim_get_current_buf()
  if vim.api.nvim_buf_is_valid(cur) and vim.api.nvim_buf_get_name(cur):lower():match "%.pdf$" then return cur end
  if last_pdf_buffer and vim.api.nvim_buf_is_valid(last_pdf_buffer) then return last_pdf_buffer end
  for _, candidate in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(candidate) and vim.api.nvim_buf_get_name(candidate):lower():match "%.pdf$" then
      return candidate
    end
  end
  return nil
end

local function buffer_path(buf)
  if not buf or not vim.api.nvim_buf_is_valid(buf) then return nil end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then return nil end
  return vim.fn.fnamemodify(name, ":p")
end

local function display(buf, page)
  local st = state()
  if not st then return end
  local book = book_for(buf)
  if not book then return end
  page = page or book.current_page_number or 1
  book:display_page(buf, page, st.opts)
  M.save_state()
end

function M.display(buf, page)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  display(buf, page)
end

function M.next(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local st = state()
  if not st then return end
  st:get_next_page(buf)
  M.save_state()
end

function M.prev(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local st = state()
  if not st then return end
  st:get_prev_page(buf)
  M.save_state()
end

function M.first(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local book = book_for(buf)
  if not book then return end
  display(buf, 1)
end

function M.last(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local book = book_for(buf)
  if not book or not book.number_of_pages then return end
  display(buf, book.number_of_pages)
end

function M.goto_page(buf, page)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  if type(page) == "string" then page = tonumber(vim.trim(page)) end
  if not page or page % 1 ~= 0 then
    utils.notify("Invalid page number", vim.log.levels.WARN, "PDF")
    return
  end
  local book = book_for(buf)
  if not book then return end
  local max = book.number_of_pages or page
  if page < 1 or page > max then
    utils.notify(string.format("Page %d is out of range (1–%d)", page, max), vim.log.levels.WARN, "PDF")
    return
  end
  display(buf, page)
end

function M.zoom(buf, delta)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local book = book_for(buf)
  if not book then return end
  book.scale = math.max(10, math.min(400, (book.scale or 60) + delta))
  book._workspace_fit = "scale"
  display(buf, book.current_page_number)
end

function M.zoom_in(buf) M.zoom(buf, 5) end
function M.zoom_out(buf) M.zoom(buf, -5) end

function M.zoom_reset(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local book = book_for(buf)
  if not book then return end
  book.scale = nil
  book._workspace_fit = "window"
  display(buf, book.current_page_number)
end

function M.fit_width(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local book = book_for(buf)
  if not book then return end
  book.scale = nil
  book._workspace_fit = "width"
  display(buf, book.current_page_number)
end

function M.fit_window(buf) M.zoom_reset(buf) end

function M.set_mode(buf, mode)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local st = state()
  if not st then return end
  local book = book_for(buf)
  if not book then return end
  st.opts.mode = mode
  pcall(st.dump, st)
  book:display_page(buf, book.current_page_number, st.opts)
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.wo[win].wrap = mode == 2
  end
end

function M.dark(buf) M.set_mode(buf, 1) end
function M.light(buf) M.set_mode(buf, 0) end
function M.text(buf) M.set_mode(buf, 2) end

function M.toggle_dark(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local st = state()
  if not st then return end
  local mode = st.opts.mode or 0
  if mode == 1 then
    M.set_mode(buf, 0)
  else
    M.set_mode(buf, 1)
  end
end

function M.add_bookmark(buf, comment)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local st = state()
  local book = buf and book_for(buf)
  if not (st and book) then return end
  comment = comment and vim.trim(comment) or nil
  if comment == "" then comment = nil end
  local page = book.current_page_number or 1
  st:add_bookmark(book, page, comment)
  utils.notify(string.format("Bookmark added: page %d", page), vim.log.levels.INFO, "PDF")
end

function M.show_bookmarks(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local st = state()
  local path = buffer_path(buf)
  if not (st and path) then return end
  if not st:get_book(path) then
    book_for(buf)
  end
  if not st:get_book(path) then
    utils.notify("This PDF is not tracked in the recent list yet", vim.log.levels.WARN, "PDF")
    return
  end
  st:show_bookmarks(buf, path)
end

function M.show_toc(buf)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local st = state()
  if not st then return end
  st:show_toc(buf)
end

function M.recent()
  if cfg().enabled == false then
    utils.notify("PDF reader is disabled in config.workspace.pdf.enabled", vim.log.levels.INFO, "PDF")
    return
  end
  local st = state()
  if not st then
    utils.notify("PDF state is unavailable", vim.log.levels.WARN, "PDF")
    return
  end
  local books = {}
  for _, book in pairs(st.books or {}) do
    if book.filepath and utils.is_file(book.filepath) then books[#books + 1] = book end
  end
  table.sort(books, function(a, b)
    return tostring(a.read_at or "") > tostring(b.read_at or "")
  end)
  if #books == 0 then
    utils.notify("No recent PDF documents", vim.log.levels.INFO, "PDF")
    return
  end
  local function select_book(book)
    if book then M.open(book.filepath, "current") end
  end
  local ok, pickers = pcall(require, "telescope.pickers")
  if ok then
    local finders = require "telescope.finders"
    local conf = require("telescope.config").values
    local actions = require "telescope.actions"
    local action_state = require "telescope.actions.state"
    pickers
      .new({}, {
        prompt_title = "Recent PDF documents",
        finder = finders.new_table {
          results = books,
          entry_maker = function(item)
            local display = string.format(
              "%s — page %s/%s — %s",
              item.filename or vim.fs.basename(item.filepath),
              tostring(item.current_page_number or 1),
              tostring(item.number_of_pages or "?"),
              tostring(item.read_at or "")
            )
            return { value = item, display = display, ordinal = display, filename = item.filepath }
          end,
        },
        sorter = conf.generic_sorter {},
        attach_mappings = function(prompt_bufnr)
          actions.select_default:replace(function()
            local selection = action_state.get_selected_entry()
            actions.close(prompt_bufnr)
            if selection then select_book(selection.value) end
          end)
          return true
        end,
      })
      :find()
    return
  end
  vim.ui.select(books, {
    prompt = "Recent PDF documents",
    format_item = function(item)
      return string.format(
        "%s (%s, page %s/%s)",
        item.filename or vim.fs.basename(item.filepath),
        tostring(item.read_at or ""),
        tostring(item.current_page_number or 1),
        tostring(item.number_of_pages or "?")
      )
    end,
  }, select_book)
end

function M.search(buf, query)
  buf = M.resolve_buffer(buf)
  if not buf then return end
  local path = buffer_path(buf)
  if not path then return end
  query = query and vim.trim(query) or ""
  if query == "" then query = vim.trim(vim.fn.input "Search PDF: ") end
  if query == "" then return end
  if not utils.executable "pdftotext" then
    utils.notify("pdftotext is required for PDF search", vim.log.levels.ERROR, "PDF")
    return
  end
  local target_buf = buf
  local ok = pcall(vim.system, { "pdftotext", "-layout", path, "-" }, { text = true }, function(result)
    if result.code ~= 0 then
      vim.schedule(function()
        utils.notify("PDF text extraction failed: " .. tostring(result.stderr or "unknown error"), vim.log.levels.ERROR, "PDF")
      end)
      return
    end
    local pages = vim.split(result.stdout or "", "\f", { plain = true })
    local needle = query:lower()
    local matches = {}
    for page_index, text in ipairs(pages) do
      local line_number = 0
      for line in (text .. "\n"):gmatch "(.-)\n" do
        line_number = line_number + 1
        if line:lower():find(needle, 1, true) then
          matches[#matches + 1] = { page = page_index, line = line_number, text = vim.trim(line):sub(1, 240) }
          if #matches >= 500 then break end
        end
      end
      if #matches >= 500 then break end
    end
    vim.schedule(function()
      if #matches == 0 then
        utils.notify("No matches for: " .. query, vim.log.levels.INFO, "PDF")
        return
      end
      if not vim.api.nvim_buf_is_valid(target_buf) then return end
      local function jump(item)
        if item then M.goto_page(target_buf, item.page) end
      end
      local tok, pickers = pcall(require, "telescope.pickers")
      if tok then
        local finders = require "telescope.finders"
        local conf = require("telescope.config").values
        local actions = require "telescope.actions"
        local action_state = require "telescope.actions.state"
        pickers
          .new({}, {
            prompt_title = "PDF search: " .. query,
            finder = finders.new_table {
              results = matches,
              entry_maker = function(item)
                local display = string.format("p.%d: %s", item.page, item.text)
                return { value = item, display = display, ordinal = display }
              end,
            },
            sorter = conf.generic_sorter {},
            attach_mappings = function(prompt_bufnr)
              actions.select_default:replace(function()
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                if selection then jump(selection.value) end
              end)
              return true
            end,
          })
          :find()
        return
      end
      vim.ui.select(matches, {
        prompt = "PDF search: " .. query,
        format_item = function(item) return string.format("p.%d: %s", item.page, item.text) end,
      }, jump)
    end)
  end)
  if not ok then utils.notify("Failed to start pdftotext", vim.log.levels.ERROR, "PDF") end
end

function M.find_buffer(path)
  if not path or path == "" then return nil end
  local abs = vim.fn.fnamemodify(path, ":p")
  local buf = vim.fn.bufnr(abs)
  if buf ~= -1 and vim.api.nvim_buf_is_valid(buf) then return buf end
  for _, candidate in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(candidate) then
      local name = vim.api.nvim_buf_get_name(candidate)
      if name ~= "" and vim.fn.fnamemodify(name, ":p") == abs then return candidate end
    end
  end
  return nil
end

function M.refresh_file(path, opts)
  opts = opts or {}
  local abs = vim.fn.fnamemodify(path, ":p")
  local buf = M.find_buffer(abs)
  if not buf then return false end
  if vim.fn.bufloaded(buf) == 0 then return false end
  local st = state()
  if not st then return false end
  local ok, book = pcall(st.get_book, st, abs)
  if not (ok and book) then
    -- buffer exists but state book may be missing; force a fresh display via BufEnter path
    if opts.focus then
      for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        pcall(vim.api.nvim_set_current_win, win)
        break
      end
    end
    return false
  end
  if book.number_of_pages then
    -- refresh page count after recompilation
    local count = require("pdfreader.utils").get_pdf_page_count(abs)
    if count then book.number_of_pages = count end
  end
  book:display_page(buf, book.current_page_number, st.opts)
  if opts.focus then
    local wins = vim.fn.win_findbuf(buf)
    if wins[1] then pcall(vim.api.nvim_set_current_win, wins[1]) end
  end
  return true
end

function M.open(path, mode)
  if cfg().enabled == false then
    utils.notify("PDF reader is disabled in config.workspace.pdf.enabled", vim.log.levels.INFO, "PDF")
    return
  end
  ensure_loaded()
  if not path or vim.trim(path) == "" then
    local input = vim.fn.input("PDF file: ", (utils.expand_path(require("config").workspace.documents.directory) or vim.fn.getcwd()) .. "/", "file")
    if type(input) ~= "string" or vim.trim(input) == "" then return end
    path = input
  end
  local abs = utils.expand_path(path)
  if not abs then
    utils.notify("Invalid PDF path", vim.log.levels.ERROR, "PDF")
    return
  end
  local valid, reason = M.validate_pdf(abs)
  if not valid then
    utils.notify("Cannot open PDF: " .. tostring(reason), vim.log.levels.ERROR, "PDF")
    return
  end
  mode = mode or "current"
  if mode == "split" then mode = "hsplit" end
  local escaped = vim.fn.fnameescape(abs)
  local cmd
  if mode == "vsplit" then
    cmd = "hide vsplit " .. escaped
  elseif mode == "hsplit" then
    cmd = "hide split " .. escaped
  elseif mode == "tab" then
    cmd = "tabedit " .. escaped
  else
    cmd = "hide edit " .. escaped
  end
  local ok, err = pcall(vim.cmd, cmd)
  if not ok then
    utils.notify("Failed to open PDF: " .. tostring(err), vim.log.levels.ERROR, "PDF")
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  vim.schedule(function() M.apply_keymaps(buf) end)
end

function M.external(path)
  if not path or vim.trim(path) == "" then
    local buf = M.resolve_buffer()
    path = buf and buffer_path(buf) or nil
  end
  if not path or vim.trim(path) == "" then
    path = vim.fn.input("PDF file: ", (utils.expand_path(require("config").workspace.documents.directory) or vim.fn.getcwd()) .. "/", "file")
  end
  path = utils.expand_path(path)
  if not path or not utils.is_file(path) then
    utils.notify("PDF file not found", vim.log.levels.ERROR, "PDF")
    return
  end
  utils.open_external(path, cfg().external)
end

function M.close(buf)
  buf = M.resolve_buffer(buf)
  if not buf then
    utils.notify("No PDF buffer to close", vim.log.levels.INFO, "PDF")
    return
  end
  M.save_state()
  local pok, placement = pcall(require, "snacks.image.placement")
  if pok then pcall(placement.clean, buf) end
  local wins = vim.fn.win_findbuf(buf)
  if #wins == 0 then
    if vim.api.nvim_buf_is_valid(buf) then pcall(vim.api.nvim_buf_delete, buf, { force = true }) end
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
  if last_pdf_buffer == buf then last_pdf_buffer = nil end
end

function M.view_from_vimtex(file)
  if not file or not utils.is_file(file) then
    utils.notify("PDF file is not ready yet: " .. tostring(file), vim.log.levels.WARN, "LaTeX")
    return
  end
  local abs = vim.fn.fnamemodify(file, ":p")
  local valid, reason = M.validate_pdf(abs)
  if not valid then
    utils.notify("PDF is not valid: " .. tostring(reason), vim.log.levels.WARN, "LaTeX")
    return
  end
  local buf = M.find_buffer(abs)
  if buf then
    local refreshed = M.refresh_file(abs, {})
    if not refreshed then
      local win = vim.fn.bufwinid(buf)
      if win ~= -1 then pcall(vim.api.nvim_set_current_win, win) end
    end
    return
  end
  M.open(abs, "vsplit")
end

function M.scroll(delta)
  local mode = state() and state().opts.mode or 0
  if mode == 2 then
    local cmd = delta > 0 and "normal! j" or "normal! k"
    pcall(vim.cmd, cmd)
    return
  end
  local key = delta > 0 and "\005" or "\025" -- <C-e> / <C-y>
  pcall(vim.api.nvim_feedkeys, key, "n", false)
end

function M.apply_keymaps(buf)
  if not buf or not vim.api.nvim_buf_is_valid(buf) then return end
  if vim.b[buf].workspace_pdf_error then
    vim.keymap.set("n", "q", function() M.close(buf) end, { buffer = buf, silent = true, desc = "Close PDF viewer" })
    return
  end
  local function map(lhs, fn, desc)
    vim.keymap.set("n", lhs, fn, { buffer = buf, silent = true, desc = desc })
  end
  map("j", function() M.scroll(1) end, "PDF: scroll down")
  map("k", function() M.scroll(-1) end, "PDF: scroll up")
  map("h", function() M.prev(buf) end, "PDF: previous page")
  map("l", function() M.next(buf) end, "PDF: next page")
  map("n", function() M.next(buf) end, "PDF: next page")
  map("p", function() M.prev(buf) end, "PDF: previous page")
  map("gg", function() M.first(buf) end, "PDF: first page")
  map("G", function() M.last(buf) end, "PDF: last page")
  map("+", function() M.zoom_in(buf) end, "PDF: zoom in")
  map("-", function() M.zoom_out(buf) end, "PDF: zoom out")
  map("=", function() M.zoom_reset(buf) end, "PDF: reset zoom / fit")
  map("/", function()
    local query = vim.trim(vim.fn.input "Search PDF: ")
    if query ~= "" then M.search(buf, query) end
  end, "PDF: search")
  map("b", function()
    vim.ui.input({ prompt = "Bookmark comment (optional): " }, function(comment)
      if comment == nil then return end
      M.add_bookmark(buf, comment)
    end)
  end, "PDF: add bookmark")
  map("B", function() M.show_bookmarks(buf) end, "PDF: show bookmarks")
  map("t", function() M.show_toc(buf) end, "PDF: table of contents")
  map("d", function() M.toggle_dark(buf) end, "PDF: toggle dark mode")
  map("q", function() M.close(buf) end, "PDF: close viewer")
end

function M.setup()
  if did_setup then return end
  did_setup = true
  local group = vim.api.nvim_create_augroup("WorkspacePdf", { clear = true })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    pattern = "*.pdf",
    callback = function(ev)
      last_pdf_buffer = ev.buf
      vim.bo[ev.buf].buftype = "nowrite"
      vim.bo[ev.buf].swapfile = false
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) then M.apply_keymaps(ev.buf) end
      end)
    end,
  })
  vim.api.nvim_create_autocmd("BufLeave", {
    group = group,
    pattern = "*.pdf",
    callback = function()
      vim.schedule(M.save_state)
    end,
  })
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function() M.save_state() end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    pattern = "*.pdf",
    callback = function(ev)
      render_gen[ev.buf] = nil
      local pok, placement = pcall(require, "snacks.image.placement")
      if pok then pcall(placement.clean, ev.buf) end
    end,
  })
end

return M
