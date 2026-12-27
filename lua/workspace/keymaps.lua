local M = {}

local feature_for = {
  ["workspace.browser"] = "browser",
  ["workspace.pdf"] = "pdf",
  ["workspace.documents"] = "documents",
  ["workspace.images"] = "images",
  ["workspace.latex"] = "latex",
  ["workspace.layouts"] = "layouts",
}

local function feature_enabled(feature)
  local section = require("config").workspace[feature]
  return not (section and section.enabled == false)
end

local function call(module, method)
  return function()
    local feature = feature_for[module]
    if feature and not feature_enabled(feature) then
      require("workspace.utils").notify("Feature is disabled: " .. feature, vim.log.levels.INFO, "Workspace")
      return
    end
    local ok, mod = pcall(require, module)
    if not ok then
      require("workspace.utils").notify("Module unavailable: " .. module, vim.log.levels.ERROR, "Workspace")
      return
    end
    mod[method]()
  end
end

local function open_browser_mode(mode)
  return function()
    if not feature_enabled "browser" then return end
    require("workspace.browser").open(nil, { mode = mode })
  end
end

local function pdf_open_mode(mode)
  return function()
    if not feature_enabled "pdf" then return end
    require("workspace.pdf").open(nil, mode)
  end
end

local function image_open_mode(mode)
  return function()
    if not feature_enabled "images" then return end
    require("workspace.images").open(nil, mode)
  end
end

function M.mappings()
  local n = {
    ["<Leader>s"] = { desc = "Study & workspace" },
    -- Browser
    ["<Leader>sb"] = { open_browser_mode "current", desc = "Browser: open URL or file" },
    ["<Leader>sg"] = { call("workspace.browser", "open_gui"), desc = "Browser: embedded graphical browser", },
    ["<Leader>st"] = { call("workspace.browser", "open_text"), desc = "Browser: embedded text browser" },
    ["<Leader>ss"] = { call("workspace.browser", "search"), desc = "Browser: search the web" },
    ["<Leader>su"] = { call("workspace.browser", "open_under_cursor"), desc = "Browser: open URL under cursor" },
    ["<Leader>sv"] = { open_browser_mode "vsplit", desc = "Browser: open in vertical split" },
    ["<Leader>sh"] = { open_browser_mode "hsplit", desc = "Browser: open in horizontal split" },
    ["<Leader>sn"] = { open_browser_mode "tab", desc = "Browser: open in new tab" },
    ["<Leader>sl"] = { call("workspace.browser", "localhost"), desc = "Browser: open localhost:3000" },
    ["<Leader>se"] = { call("workspace.browser", "external"), desc = "Browser: open in external browser" },
    ["<Leader>sr"] = { call("workspace.browser", "reload"), desc = "Browser: reload page" },
    ["<Leader>s["] = { call("workspace.browser", "back"), desc = "Browser: back" },
    ["<Leader>s]"] = { call("workspace.browser", "forward"), desc = "Browser: forward" },
    ["<Leader>sx"] = { call("workspace.browser", "close"), desc = "Browser: close" },
    -- PDF reader
    ["<Leader>sp"] = { desc = "PDF reader" },
    ["<Leader>spo"] = { pdf_open_mode "current", desc = "PDF: open" },
    ["<Leader>spv"] = { pdf_open_mode "vsplit", desc = "PDF: open in vertical split" },
    ["<Leader>sph"] = { pdf_open_mode "hsplit", desc = "PDF: open in horizontal split" },
    ["<Leader>spt"] = { pdf_open_mode "tab", desc = "PDF: open in new tab" },
    ["<Leader>spr"] = { call("workspace.pdf", "recent"), desc = "PDF: recent documents" },
    ["<Leader>spb"] = { call("workspace.pdf", "show_bookmarks"), desc = "PDF: bookmarks" },
    ["<Leader>spc"] = { call("workspace.pdf", "show_toc"), desc = "PDF: table of contents" },
    ["<Leader>sps"] = { call("workspace.pdf", "search"), desc = "PDF: search document" },
    ["<Leader>spd"] = { call("workspace.pdf", "toggle_dark"), desc = "PDF: toggle dark mode" },
    ["<Leader>spe"] = { call("workspace.pdf", "external"), desc = "PDF: open externally" },
    ["<Leader>spq"] = { call("workspace.pdf", "close"), desc = "PDF: close viewer" },
    -- Documents
    ["<Leader>sd"] = { desc = "Documents" },
    ["<Leader>sdo"] = { call("workspace.documents", "open"), desc = "Document: open" },
    ["<Leader>sdp"] = { call("workspace.documents", "preview"), desc = "Document: preview read-only" },
    ["<Leader>sde"] = { call("workspace.documents", "external"), desc = "Document: open externally" },
    ["<Leader>so"] = { call("workspace.documents", "open_under_cursor"), desc = "Document: open link or attachment under cursor" },
    -- Images
    ["<Leader>si"] = { desc = "Images" },
    ["<Leader>sio"] = { image_open_mode "current", desc = "Image: open" },
    ["<Leader>siv"] = { image_open_mode "vsplit", desc = "Image: open in vertical split" },
    ["<Leader>sih"] = { image_open_mode "hsplit", desc = "Image: open in horizontal split" },
    ["<Leader>sit"] = { image_open_mode "tab", desc = "Image: open in new tab" },
    ["<Leader>sie"] = { call("workspace.images", "external"), desc = "Image: open externally" },
    -- Workspaces
    ["<Leader>sw"] = { desc = "Workspaces" },
    ["<Leader>sws"] = { call("workspace.layouts", "study"), desc = "Workspace: study (notes + PDF)" },
    ["<Leader>swr"] = { call("workspace.layouts", "research"), desc = "Workspace: research (notes + browser)" },
    ["<Leader>swd"] = { call("workspace.layouts", "dev"), desc = "Workspace: dev (source + browser + terminal)" },
    ["<Leader>swl"] = { call("workspace.layouts", "latex"), desc = "Workspace: LaTeX (source + PDF)" },
  }
  local x = {
    ["<Leader>su"] = { call("workspace.browser", "open_under_cursor"), desc = "Browser: open selected URL" },
    ["<Leader>so"] = { call("workspace.documents", "open_under_cursor"), desc = "Document: open selected link" },
  }
  return { n = n, x = x }
end

return M
