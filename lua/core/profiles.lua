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
    obsidian = false,
  },
  backups = {
    enabled = true,
    keep = 15,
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
