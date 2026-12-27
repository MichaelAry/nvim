local utils = require "workspace.utils"

local M = {}
local did_setup = false

local function browser() return require "workspace.browser" end
local function pdf() return require "workspace.pdf" end
local function documents() return require "workspace.documents" end
local function images() return require "workspace.images" end
local function layouts() return require "workspace.layouts" end

local function safe(title, fn)
  return function(opts)
    local ok, err = xpcall(function() fn(opts or {}) end, debug.traceback)
    if not ok then
      utils.notify(title .. " failed: " .. tostring(err), vim.log.levels.ERROR, title)
    end
  end
end

local function first_arg(opts)
  if opts.fargs and opts.fargs[1] then return opts.fargs[1] end
  local args = vim.trim(opts.args or "")
  if args ~= "" then return args end
  return nil
end

local function joined_args(opts)
  if opts.fargs and #opts.fargs > 0 then return table.concat(opts.fargs, " ") end
  return vim.trim(opts.args or "")
end

local function file_complete(arglead, cmdline, cursorpos)
  return vim.fn.getcompletion(arglead, "file")
end

local function pdf_complete(arglead, cmdline, cursorpos)
  local results = {}
  for _, item in ipairs(vim.fn.getcompletion(arglead, "file")) do
    if item:match "/$" or item:lower():match "%.pdf$" or vim.fn.isdirectory(item) == 1 then
      results[#results + 1] = item
    end
  end
  return results
end

local function browser_complete(arglead, cmdline, cursorpos)
  return browser().complete(arglead)
end

local function create(name, fn, opts)
  local wcfg = require("config").workspace
  if wcfg.browser.enabled == false and name:match "^Browser" then return end
  if wcfg.pdf.enabled == false and name:match "^Pdf" then return end
  if wcfg.documents.enabled == false and name:match "^Document" then return end
  if wcfg.images.enabled == false and name:match "^Image" then return end
  if wcfg.latex.enabled == false and name == "LatexWorkspace" then return end
  if wcfg.layouts.enabled == false and name:match "Workspace$" then return end
  if vim.fn.exists(":" .. name) ~= 0 then return end
  opts = opts or {}
  opts.desc = opts.desc or name
  pcall(vim.api.nvim_create_user_command, name, fn, opts)
end

function M.setup()
  if did_setup then return end
  did_setup = true

  -- Browser commands
  create("Browser", safe("Browser", function(opts) browser().open(first_arg(opts), { mode = "current" }) end), {
    nargs = "?",
    complete = browser_complete,
    desc = "Open a URL or local file in the configured embedded browser",
  })
  create("BrowserSplit", safe("BrowserSplit", function(opts) browser().open(first_arg(opts), { mode = "hsplit" }) end), {
    nargs = "?",
    complete = browser_complete,
    desc = "Open the browser in a horizontal split",
  })
  create("BrowserVSplit", safe("BrowserVSplit", function(opts) browser().open(first_arg(opts), { mode = "vsplit" }) end), {
    nargs = "?",
    complete = browser_complete,
    desc = "Open the browser in a vertical split",
  })
  create("BrowserTab", safe("BrowserTab", function(opts) browser().open(first_arg(opts), { mode = "tab" }) end), {
    nargs = "?",
    complete = browser_complete,
    desc = "Open the browser in a new tab",
  })
  create("BrowserText", safe("BrowserText", function(opts)
    browser().open(first_arg(opts), { mode = "current", backend = "text" })
  end), {
    nargs = "?",
    complete = browser_complete,
    desc = "Open a URL in the integrated text browser (w3m/lynx/elinks)",
  })
  create("BrowserGUI", safe("BrowserGUI", function(opts)
    browser().open(first_arg(opts), { mode = "current", backend = "graphical" })
  end), {
    nargs = "?",
    complete = browser_complete,
    desc = "Open a URL in the embedded graphical browser (shoji)",
  })
  create("BrowserExternal", safe("BrowserExternal", function(opts)
    browser().external(first_arg(opts))
  end), {
    nargs = "?",
    complete = browser_complete,
    desc = "Open a URL or file in the external system browser",
  })
  create("BrowserSearch", safe("BrowserSearch", function(opts)
    browser().search(joined_args(opts), { mode = "current" })
  end), {
    nargs = "*",
    desc = "Search the web with the configured search engine",
  })
  create("BrowserOpenUnderCursor", safe("BrowserOpenUnderCursor", function(opts)
    if opts.range and opts.range > 0 and opts.line1 and opts.line2 then
      local text = table.concat(vim.fn.getline(opts.line1, opts.line2), "\n")
      local target = utils.extract_target(text)
      if target then
        browser().open(target, { mode = "current" })
        return
      end
    end
    browser().open_under_cursor("current")
  end), {
    range = true,
    desc = "Open the URL under the cursor or in the selection",
  })
  create("BrowserLocalhost", safe("BrowserLocalhost", function(opts)
    browser().localhost(first_arg(opts) or "3000", { mode = "current" })
  end), {
    nargs = "?",
    desc = "Open http://127.0.0.1:<port> (default 3000) in the browser",
  })
  create("BrowserReload", safe("BrowserReload", function() browser().reload() end), { desc = "Reload the active browser page" })
  create("BrowserBack", safe("BrowserBack", function() browser().back() end), { desc = "Browser history: back" })
  create("BrowserForward", safe("BrowserForward", function() browser().forward() end), { desc = "Browser history: forward" })
  create("BrowserClose", safe("BrowserClose", function() browser().close() end), { desc = "Close the active browser buffer cleanly" })

  -- PDF commands
  create("PdfOpen", safe("PdfOpen", function(opts) pdf().open(first_arg(opts), "current") end), {
    nargs = "?",
    complete = pdf_complete,
    desc = "Open a PDF in the integrated reader",
  })
  create("PdfSplit", safe("PdfSplit", function(opts) pdf().open(first_arg(opts), "hsplit") end), {
    nargs = "?",
    complete = pdf_complete,
    desc = "Open a PDF in a horizontal split",
  })
  create("PdfVSplit", safe("PdfVSplit", function(opts) pdf().open(first_arg(opts), "vsplit") end), {
    nargs = "?",
    complete = pdf_complete,
    desc = "Open a PDF in a vertical split",
  })
  create("PdfTab", safe("PdfTab", function(opts) pdf().open(first_arg(opts), "tab") end), {
    nargs = "?",
    complete = pdf_complete,
    desc = "Open a PDF in a new tab",
  })
  create("PdfNext", safe("PdfNext", function() pdf().next() end), { desc = "PDF: next page" })
  create("PdfPrev", safe("PdfPrev", function() pdf().prev() end), { desc = "PDF: previous page" })
  create("PdfFirst", safe("PdfFirst", function() pdf().first() end), { desc = "PDF: first page" })
  create("PdfLast", safe("PdfLast", function() pdf().last() end), { desc = "PDF: last page" })
  create("PdfPage", safe("PdfPage", function(opts)
    local value = first_arg(opts)
    if not value then value = vim.fn.input "Page: " end
    pdf().goto_page(nil, value)
  end), {
    nargs = "?",
    desc = "PDF: jump to a specific page",
  })
  create("PdfZoomIn", safe("PdfZoomIn", function() pdf().zoom_in() end), { desc = "PDF: zoom in" })
  create("PdfZoomOut", safe("PdfZoomOut", function() pdf().zoom_out() end), { desc = "PDF: zoom out" })
  create("PdfZoomReset", safe("PdfZoomReset", function() pdf().zoom_reset() end), { desc = "PDF: reset zoom / fit to window" })
  create("PdfFitWidth", safe("PdfFitWidth", function() pdf().fit_width() end), { desc = "PDF: fit page width" })
  create("PdfFitWindow", safe("PdfFitWindow", function() pdf().fit_window() end), { desc = "PDF: fit page to window" })
  create("PdfDark", safe("PdfDark", function() pdf().dark() end), { desc = "PDF: dark rendering mode" })
  create("PdfLight", safe("PdfLight", function() pdf().light() end), { desc = "PDF: original colors rendering mode" })
  create("PdfText", safe("PdfText", function() pdf().text() end), { desc = "PDF: text-only mode (pdftotext)" })
  create("PdfSearch", safe("PdfSearch", function(opts) pdf().search(nil, joined_args(opts)) end), {
    nargs = "*",
    desc = "PDF: search text across the current document",
  })
  create("PdfBookmark", safe("PdfBookmark", function(opts) pdf().add_bookmark(nil, joined_args(opts)) end), {
    nargs = "*",
    desc = "PDF: add a bookmark for the current page",
  })
  create("PdfBookmarks", safe("PdfBookmarks", function() pdf().show_bookmarks() end), { desc = "PDF: picker with bookmarks" })
  create("PdfToc", safe("PdfToc", function() pdf().show_toc() end), { desc = "PDF: table of contents picker" })
  create("PdfRecent", safe("PdfRecent", function() pdf().recent() end), { desc = "PDF: picker with recent documents" })
  create("PdfExternal", safe("PdfExternal", function(opts) pdf().external(first_arg(opts)) end), {
    nargs = "?",
    complete = pdf_complete,
    desc = "PDF: open with an external viewer",
  })
  create("PdfClose", safe("PdfClose", function() pdf().close() end), { desc = "PDF: close the active viewer" })

  -- Document commands
  create("DocumentOpen", safe("DocumentOpen", function(opts) documents().open(first_arg(opts), "current") end), {
    nargs = "?",
    complete = file_complete,
    desc = "Open a document with the appropriate viewer",
  })
  create("DocumentPreview", safe("DocumentPreview", function(opts) documents().preview(first_arg(opts), "current") end), {
    nargs = "?",
    complete = file_complete,
    desc = "Open a read-only document preview",
  })
  create("DocumentExternal", safe("DocumentExternal", function(opts) documents().external(first_arg(opts)) end), {
    nargs = "?",
    complete = file_complete,
    desc = "Open a document with the system application",
  })

  -- Image commands
  create("ImageOpen", safe("ImageOpen", function(opts) images().open(first_arg(opts), "current") end), {
    nargs = "?",
    complete = file_complete,
    desc = "Open an image in the integrated image viewer",
  })
  create("ImageVSplit", safe("ImageVSplit", function(opts) images().open(first_arg(opts), "vsplit") end), {
    nargs = "?",
    complete = file_complete,
    desc = "Open an image in a vertical split",
  })
  create("ImageHSplit", safe("ImageHSplit", function(opts) images().open(first_arg(opts), "hsplit") end), {
    nargs = "?",
    complete = file_complete,
    desc = "Open an image in a horizontal split",
  })
  create("ImageTab", safe("ImageTab", function(opts) images().open(first_arg(opts), "tab") end), {
    nargs = "?",
    complete = file_complete,
    desc = "Open an image in a new tab",
  })
  create("ImageExternal", safe("ImageExternal", function(opts) images().external(first_arg(opts)) end), {
    nargs = "?",
    complete = file_complete,
    desc = "Open an image with the system application",
  })
  create("ImageZoomIn", safe("ImageZoomIn", function() images().zoom_in() end), { desc = "Image: zoom in" })
  create("ImageZoomOut", safe("ImageZoomOut", function() images().zoom_out() end), { desc = "Image: zoom out" })
  create("ImageZoomReset", safe("ImageZoomReset", function() images().zoom_reset() end), { desc = "Image: fit to window" })
  create("ImageFit", safe("ImageFit", function() images().zoom_reset() end), { desc = "Image: fit to window" })
  create("ImageClose", safe("ImageClose", function() images().close() end), { desc = "Image: close the active image buffer" })

  -- Workspace layout commands
  create("StudyWorkspace", safe("StudyWorkspace", function(opts)
    layouts().study(opts.fargs[1], opts.fargs[2])
  end), {
    nargs = "*",
    complete = file_complete,
    desc = "New tab: notes on the left, PDF on the right",
  })
  create("ResearchWorkspace", safe("ResearchWorkspace", function(opts)
    layouts().research(opts.fargs[1], opts.fargs[2])
  end), {
    nargs = "*",
    complete = file_complete,
    desc = "New tab: notes on the left, browser on the right",
  })
  create("DevWorkspace", safe("DevWorkspace", function(opts)
    layouts().dev(opts.fargs[1], opts.fargs[2])
  end), {
    nargs = "*",
    complete = file_complete,
    desc = "New tab: source code, browser preview and terminal",
  })
  create("LatexWorkspace", safe("LatexWorkspace", function(opts)
    layouts().latex(opts.fargs[1])
  end), {
    nargs = "?",
    complete = file_complete,
    desc = "New tab: LaTeX source and compiled PDF preview",
  })
end

return M
