local utils = require "workspace.utils"

local M = {}

local function exec(name) return vim.fn.executable(name) == 1 end

local function version_of(cmd)
  if not exec(cmd) then return nil end
  local ok, result = pcall(vim.system, { cmd, "--version" }, { text = true, timeout = 3000 })
  if not ok then return nil end
  local out = result:wait()
  if out.code ~= 0 then return nil end
  return (out.stdout or ""):match "[^\r\n]+"
end

local function lazy_installed(name)
  return utils.is_dir(vim.fn.stdpath "data" .. "/lazy/" .. name)
end

function M.check()
  local health = vim.health
  local cfg = require("config").workspace
  health.start "Neovim & terminal"
  local version = vim.version()
  if vim.fn.has "nvim-0.12" == 1 then
    health.ok("Neovim " .. tostring(version) .. " (0.12+ APIs available)")
  else
    health.error("Neovim " .. tostring(version) .. " is older than the required 0.12")
  end
  if type(vim.api.nvim_ui_send) == "function" then
    health.ok "nvim_ui_send is available"
  else
    health.error "nvim_ui_send is missing (required for shoji graphical embedding)"
  end
  local term = (vim.env.TERM or ""):lower()
  health.info("TERM=" .. (vim.env.TERM or "<unset>") .. ", UI count=" .. tostring(#vim.api.nvim_list_uis()))
  local is_kitty = vim.env.KITTY_WINDOW_ID ~= nil or term:find("kitty", 1, true) ~= nil
  local is_ghostty = term:find("ghostty", 1, true) ~= nil or vim.env.GHOSTTY_RESOURCES_DIR ~= nil
  if is_kitty or is_ghostty then
    health.ok("Terminal looks like kitty/ghostty (kitty graphics + unicode placeholders expected)")
  else
    health.warn("Current TERM is not kitty/ghostty; graphical shoji and inline images will be unavailable")
  end
  if vim.env.TMUX and vim.env.TMUX ~= "" then
    health.warn "tmux detected: shoji embed is not supported inside tmux; text browser fallback is available"
  end
  if vim.env.SSH_CONNECTION or vim.env.SSH_CLIENT then
    health.info "SSH session detected: text browser and PDF text mode are safest; shoji needs inline frames"
  end

  health.start "Browser"
  local bcfg = cfg.browser
  local names = { "w3m", "lynx", "elinks" }
  local found_text = {}
  for _, name in ipairs(names) do
    if exec(name) then found_text[#found_text + 1] = name end
  end
  if #found_text > 0 then
    health.ok("Text browser available: " .. table.concat(found_text, ", "))
    local selected = require("workspace.browser").text_browser()
    health.info("Configured/selected text browser: " .. tostring(selected))
  else
    health.error("No text browser found (install w3m, lynx or elinks)")
  end
  local backend = bcfg.backend or "auto"
  health.info("Configured default backend: " .. tostring(backend))
  local search_engine = bcfg.search_engine or "duckduckgo"
  health.info("Default search engine: " .. tostring(search_engine))

  health.start "Graphical browser (shoji, experimental)"
  if bcfg.graphical.enabled == false then
    health.info "Graphical browser is disabled in config"
  else
    local bin = require("workspace.browser").shoji_bin()
    if bin then
      health.ok("shoji launcher: " .. bin)
    else
      health.error("shoji launcher not found (expected in PATH or config.workspace.browser.graphical.shoji_bin)")
    end
    if lazy_installed "shoji" then
      health.ok "shoji Neovim Lua module is installed"
    else
      health.warn "shoji Neovim Lua module is not installed (run :Lazy install)"
    end
    if exec "docker" then
      local image = bcfg.graphical.container_image or "shoji:0.4.0"
      local ok, result = pcall(vim.system, { "docker", "image", "inspect", image }, { text = true, timeout = 4000 })
      if ok and result and result:wait().code == 0 then
        health.ok("Container image present: " .. image)
      else
        health.error("Container image missing: " .. image .. " (build from scripts/shoji-container/Dockerfile)")
      end
      health.info "Container runs non-privileged (cap-drop ALL, no docker socket, no home mount, read-only document mount)"
      health.warn "WebKit's inner sandbox is disabled inside the upstream container; isolation relies on the container boundary"
    else
      health.error "docker is not available; graphical browser cannot run"
    end
    local gui_ok, reason = require("workspace.browser").gui_available(true)
    if gui_ok then
      health.ok "Embedded graphical browser requirements satisfied for this session"
    else
      health.warn("Graphical embedding unavailable in this session: " .. tostring(reason))
    end
    health.info "Graphical rendering must be verified visually in kitty/ghostty; headless checks cannot prove pixels"
  end

  health.start "PDF reader"
  local pdf = require "workspace.pdf"
  local pdf_tools = { "pdftoppm", "pdftotext", "pdfinfo", "pdftohtml", "magick", "gs" }
  for _, tool in ipairs(pdf_tools) do
    if exec(tool) then
      health.ok("Tool: " .. tool)
    elseif tool == "gs" then
      health.warn "Tool: gs (Ghostscript) not found; Poppler backend is used, ImageMagick fallback may fail"
    elseif tool == "magick" then
      health.warn "Tool: magick not found; dark mode conversion will be unavailable"
    else
      health.error("Required PDF tool not found: " .. tool)
    end
  end
  if lazy_installed "pdfreader.nvim" then
    health.ok "pdfreader.nvim plugin installed"
  else
    health.error "pdfreader.nvim plugin not installed (run :Lazy install)"
  end
  if lazy_installed "snacks.nvim" then
    health.ok "snacks.nvim image renderer installed"
  else
    health.error "snacks.nvim is required for PDF page rendering"
  end
  if lazy_installed "telescope.nvim" then
    health.ok "telescope.nvim installed (bookmark/recent/ToC/search pickers)"
  else
    health.warn "telescope.nvim missing; pickers fall back to vim.ui.select where implemented"
  end
  health.info("Render backend: Poppler pdftoppm at " .. tostring(cfg.pdf.render_quality or 150) .. " DPI, lazy one-page rendering")
  local cache_ok = pcall(utils.cache_dir, "pdf")
  if cache_ok then
    local dir = utils.cache_dir "pdf"
    local access = vim.uv.fs_access(dir, "W")
    if access then
      health.ok("PDF cache writable: " .. dir)
    else
      health.error("PDF cache not writable: " .. dir)
    end
    health.info("Cache limits: " .. tostring(cfg.pdf.cache_pages or 200) .. " files / " .. tostring(cfg.pdf.cache_limit_mb or 256) .. " MB")
  else
    health.error "Cannot create PDF cache directory"
  end
  health.info("Dark mode default: " .. tostring(cfg.pdf.dark_mode == true) .. "; remember position: " .. tostring(cfg.pdf.remember_position ~= false))

  health.start "Images"
  if lazy_installed "snacks.nvim" then
    health.ok "snacks.nvim installed (image viewer and inline document images)"
    local ok, Snacks = pcall(require, "snacks")
    if ok then
      local image_cfg = Snacks.config and Snacks.config.image or {}
      if image_cfg.enabled == false then
        health.warn "snacks image plugin is disabled in Snacks config"
      else
        health.ok "snacks image plugin is enabled"
      end
      local supported, reason = pcall(function() return Snacks.image.supports_terminal() end)
      if supported and reason then
        health.ok "Terminal reported as supporting kitty graphics"
      else
        health.warn "Terminal graphics not confirmed by Snacks; images will show a fallback message in this session"
      end
      health.info("Formats: " .. table.concat(image_cfg.formats or {}, ", "))
    end
  else
    health.error "snacks.nvim not installed"
  end
  if exec "magick" then
    health.ok "ImageMagick magick available for format conversion (SVG/TIFF/WebP/AVIF etc.)"
  else
    health.warn "ImageMagick magick not found; PNG display still works"
  end
  health.info("Remote images in Markdown: " .. ((cfg.images.allow_remote and "allowed") or "blocked by default"))

  health.start "Documents"
  if exec "pandoc" then
    health.ok("pandoc: " .. tostring(version_of "pandoc"))
  else
    health.error "pandoc not found; DOCX/ODT/RTF/EPUB previews unavailable (PDF/text/Markdown/HTML still work)"
  end
  if exec "libreoffice" or exec "soffice" then
    health.info "LibreOffice present (optional fallback, not used automatically)"
  else
    health.info "LibreOffice not installed (not required; pandoc handles previews)"
  end
  if exec "antiword" then health.info "antiword available (legacy .doc, optional)" end
  local doc_cache = utils.cache_dir "documents"
  if doc_cache and vim.uv.fs_access(doc_cache, "W") then
    health.ok("Document preview cache writable: " .. doc_cache)
  else
    health.error "Document preview cache is not writable"
  end
  if exec "xdg-open" then
    health.ok "xdg-open available for :BrowserExternal / :DocumentExternal"
  else
    health.warn "xdg-open not found; external opening depends on vim.ui.open"
  end

  health.start "Markdown, notes and mathematics"
  if lazy_installed "render-markdown.nvim" then
    health.ok "render-markdown.nvim installed"
  else
    health.warn "render-markdown.nvim not installed"
  end
  if lazy_installed "markdown-preview.nvim" then
    health.ok "markdown-preview.nvim installed (external HTML preview)"
  else
    health.warn "markdown-preview.nvim not installed"
  end
  if lazy_installed "obsidian.nvim" then
    if require("config").optional.obsidian then
      health.ok "obsidian.nvim installed and enabled"
    else
      health.info "obsidian.nvim installed but disabled in config.optional.obsidian"
    end
    local vault = vim.env.OBSIDIAN_VAULT
    if not vault then
      for _, candidate in ipairs { vim.fn.expand "~/Documents/Main", vim.fn.expand "~/notes" } do
        if utils.is_dir(candidate .. "/.obsidian") then
          vault = candidate
          break
        end
      end
    end
    if vault and utils.is_dir(vault) then
      health.ok("Obsidian vault detected: " .. vault)
    else
      health.warn "No Obsidian vault detected (set OBSIDIAN_VAULT or create/choose a vault; existing vaults are not modified)"
    end
  else
    health.warn "obsidian.nvim not installed (run :Lazy install)"
  end
  if exec "pdflatex" or exec "xelatex" or exec "lualatex" then
    health.ok("TeX engine available: " .. tostring(version_of "pdflatex" or "xelatex/lualatex"))
  else
    health.warn "No TeX engine found; VimTeX compilation unavailable"
  end
  if lazy_installed "vimtex" then health.ok "VimTeX installed" else health.warn "VimTeX not installed" end
  if exec "latexmk" then
    health.ok "latexmk available (continuous VimTeX compilation)"
  else
    health.info "latexmk not found; VimTeX uses configured pdflatex fallback"
  end
  if exec "tectonic" then
    health.info "tectonic available (optional Snacks math fallback)"
  else
    health.info "tectonic not found; Snacks math rendering uses pdflatex"
  end
  local latex_config = cfg.latex or {}
  health.info("LaTeX viewer method: workspace (integrated); auto preview: " .. tostring(latex_config.auto_preview ~= false))
  health.info "Shell escape is not enabled by this configuration"

  health.start "Configuration & integration"
  local plugins = { "shoji", "pdfreader.nvim", "snacks.nvim", "telescope.nvim", "render-markdown.nvim", "obsidian.nvim" }
  for _, name in ipairs(plugins) do
    if lazy_installed(name) then
      health.ok("Lazy plugin directory: " .. name)
    else
      health.warn("Lazy plugin missing: " .. name)
    end
  end
  local augroups = { "WorkspaceBrowser", "WorkspacePdf", "WorkspaceImages", "WorkspaceDocuments", "WorkspaceLatex" }
  for _, group in ipairs(augroups) do
    local ok, autocmds = pcall(vim.api.nvim_get_autocmds, { group = group })
    if ok and type(autocmds) == "table" and #autocmds > 0 then
      health.ok(string.format("Augroup %s: %d autocmd(s)", group, #autocmds))
    else
      health.warn("Augroup missing: " .. group)
    end
  end
  for _, dir in ipairs { utils.cache_dir "pdf", utils.cache_dir "documents" } do
    if vim.uv.fs_access(dir, "W") then
      health.ok("Writable cache: " .. dir)
    else
      health.error("Cache is not writable: " .. dir)
    end
  end
  local state_dir = utils.state_dir "browser"
  if vim.uv.fs_access(state_dir, "W") then
    health.ok("Writable state: " .. state_dir)
  else
    health.error "State directory is not writable"
  end
  if vim.fn.exists ":Browser" == 2 and vim.fn.exists ":PdfOpen" == 2 and vim.fn.exists ":DocumentOpen" == 2 then
    health.ok "Workspace commands are registered (:Browser, :PdfOpen, :DocumentOpen, ...)"
  else
    health.warn "Some workspace commands are missing; ensure require('workspace').setup() ran"
  end
  health.info "See docs/nvim-workspace.md for usage, configuration and rollback instructions"
end

return M
