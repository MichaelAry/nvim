-- Profiles and user settings.
-- A profile selects the Mason tool set and availability of optional features.
local M = {}

local presets = {
  minimal = {
    features = { debugging = false, testing = false, http = false, database = false, markdown = false, latex = false, rust = false },
    ui = { rainbow_delimiters = false, smooth_scroll = true, auto_resize_windows = false, current_scope = false },
  },
  web = {
    features = { debugging = true, testing = true, http = true, database = false, markdown = true, latex = false, rust = false },
    ui = { rainbow_delimiters = true, smooth_scroll = true, auto_resize_windows = true, current_scope = true },
  },
  systems = {
    features = { debugging = true, testing = true, http = false, database = false, markdown = false, latex = false, rust = true },
    ui = { rainbow_delimiters = true, smooth_scroll = true, auto_resize_windows = true, current_scope = true },
  },
  backend = {
    features = { debugging = true, testing = true, http = true, database = true, markdown = true, latex = false, rust = false },
    ui = { rainbow_delimiters = true, smooth_scroll = true, auto_resize_windows = true, current_scope = true },
  },
  full = {
    features = { debugging = true, testing = true, http = true, database = true, markdown = true, latex = true, rust = true },
    ui = { rainbow_delimiters = true, smooth_scroll = true, auto_resize_windows = true, current_scope = true },
  },
}

local defaults = {
  profile = "full",
  ui = {
    monochrome = true,
    focus_width = 104,
    notifications = true,
    auto_resize_windows = true,
    smooth_scroll = true,
    current_scope = true,
    rainbow_delimiters = true,
  },
  editor = {
    format_on_save = true,
    auto_restore_session = true,
    russian_layout = true,
  },
  features = {
    debugging = true,
    testing = true,
    http = true,
    database = true,
    markdown = true,
    latex = true,
    rust = true,
  },
  optional = {
    hardtime = false,
    obsidian = true,
  },
  backups = {
    enabled = true,
    keep = 15,
  },
  workspace = {
    browser = {
      enabled = true,
      backend = "auto", -- auto | text | graphical | external
      text_browser = "auto", -- auto | w3m | lynx | elinks
      search_engine = "duckduckgo", -- duckduckgo | google | startpage | wikipedia | yandex
      search_url = nil, -- optional custom search URL prefix; %s is replaced with the encoded query
      home = "https://duckduckgo.com/",
      external = "xdg-open",
      graphical = {
        enabled = true,
        shoji_bin = "shoji",
        docker = "docker",
        container_image = "shoji:0.4.0",
      },
    },
    pdf = {
      enabled = true,
      dark_mode = false,
      render_quality = 150, -- DPI used by pdftoppm
      cache_pages = 200,
      cache_limit_mb = 256,
      remember_position = true,
      external = "xdg-open",
    },
    images = {
      enabled = true,
      allow_remote = false, -- remote Markdown images are blocked unless explicitly enabled
      external = "xdg-open",
    },
    documents = {
      enabled = true,
      directory = vim.fn.expand "~/Documents",
      cache_files = 100,
      cache_limit_mb = 32,
      external = "xdg-open",
    },
    latex = {
      enabled = true,
      auto_preview = true,
    },
    layouts = {
      enabled = true,
      split_direction = "vertical", -- vertical (side by side) | horizontal (stacked)
      split_ratio = 0.5, -- fraction of columns/rows used by the first pane
      terminal_height = 12,
      dev_url = "http://127.0.0.1:3000",
    },
  },
}

local tool_groups = {
  core = {
    "lua-language-server",
    "stylua",
    "tree-sitter-cli",
    "bash-language-server",
    "shfmt",
    "shellcheck",
    "json-lsp",
    "yaml-language-server",
    "taplo",
  },
  web = {
    "html-lsp",
    "css-lsp",
    "emmet-language-server",
    "tailwindcss-language-server",
    "typescript-language-server",
    "eslint-lsp",
    "biome",
    "prettier",
    "js-debug-adapter",
    "firefox-debug-adapter",
  },
  systems = {
    "clangd",
    "codelldb",
    "gopls",
    "delve",
    "rust-analyzer",
    "bash-debug-adapter",
  },
  backend = {
    "pyright",
    "ruff",
    "debugpy",
    "csharp-language-server",
    "netcoredbg",
    "java-debug-adapter",
    "sqls",
    "dockerfile-language-server",
    "docker-compose-language-service",
  },
  docs = {
    "marksman",
    "texlab",
    "latexindent",
  },
}

local profile_tools = {
  minimal = { "core" },
  web = { "core", "web" },
  systems = { "core", "systems" },
  backend = { "core", "backend" },
  full = { "core", "web", "systems", "backend", "docs" },
}

local function read_local()
  local ok, value = pcall(require, "local")
  if ok and type(value) == "table" then return value end
  return {}
end

function M.load()
  local local_cfg = read_local()
  local profile = vim.env.NVIM_PROFILE or vim.g.nvim_profile or local_cfg.profile or defaults.profile
  if not presets[profile] then profile = "full" end
  local preset = presets[profile] or presets.full
  local cfg = vim.tbl_deep_extend("force", defaults, preset, local_cfg)
  cfg.profile = profile
  cfg.ui.icons = vim.env.NVIM_ASCII ~= "1"
  cfg.features.discord = vim.env.NVIM_DISCORD == "1" or local_cfg.features and local_cfg.features.discord or false
  cfg._tool_groups = tool_groups
  cfg._profile_tools = profile_tools
  return cfg
end

function M.tools(profile)
  local cfg = require("config")
  profile = profile or cfg.profile
  local groups = profile_tools[profile] or profile_tools.full
  local seen, result = {}, {}
  for _, group in ipairs(groups) do
    for _, name in ipairs(tool_groups[group] or {}) do
      if not seen[name] then
        seen[name] = true
        result[#result + 1] = name
      end
    end
  end
  return result
end

function M.profiles() return vim.tbl_keys(presets) end

return M
