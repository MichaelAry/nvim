local cfg = require "config"
local languages = require "languages"
local toolchains = require "core.toolchains"

return {
  "AstroNvim/astrolsp",
  opts = {
    -- Mason's AstroNvim integration enables installed servers automatically.
    servers = toolchains.local_jdtls and { "jdtls" } or {},
    -- AstroCore already defines the group. Re-adding it on each attach duplicates it in which-key.
    mappings = { n = { ["<Leader>l"] = false }, v = { ["<Leader>l"] = false } },
    features = { signature_help = false, inlay_hints = false, semantic_tokens = true },
    formatting = {
      format_on_save = {
        enabled = cfg.editor.format_on_save,
        filter = function(buf) return not require("astrocore.buffer").is_large(buf) end,
      },
      -- Use StyLua, shfmt, Prettier and native Ruff instead of competing edits.
      disabled = {
        "lua_ls",
        "bashls",
        "ts_ls",
        "html",
        "cssls",
        "jsonls",
        "yamlls",
        "docker_compose_language_service",
        "pyright",
        "biome",
      },
      timeout_ms = 2500,
    },
    config = languages.lsp(),
    on_attach = function(client)
      if client.name == "ruff" then client.server_capabilities.hoverProvider = false end
    end,
  },
}
