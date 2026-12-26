-- Only the bundled latexindent executable needs Fedora's legacy libcrypt.
local compat = vim.fn.stdpath "data" .. "/sdk/latexindent/lib"
local tex_env
if vim.uv.fs_stat(compat .. "/libcrypt.so.1") then
  tex_env = { LD_LIBRARY_PATH = compat .. (vim.env.LD_LIBRARY_PATH and ":" .. vim.env.LD_LIBRARY_PATH or "") }
end

return {
  "AstroNvim/astrolsp",
  opts = {
    -- Mason's AstroNvim integration enables installed servers automatically.
    servers = require("toolchains").local_jdtls and { "jdtls" } or {},
    -- AstroCore already defines the group. Re-adding it on each attach duplicates it in which-key.
    mappings = { n = { ["<Leader>l"] = false }, v = { ["<Leader>l"] = false } },
    features = { signature_help = true, inlay_hints = false, semantic_tokens = true },
    formatting = {
      format_on_save = {
        enabled = true,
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
      },
      timeout_ms = 2500,
    },
    config = {
      texlab = {
        cmd_env = tex_env,
        settings = {
          texlab = { build = { executable = "pdflatex", args = { "-interaction=nonstopmode", "-synctex=1", "%f" } } },
        },
      },
      rust_analyzer = {
        settings = { ["rust-analyzer"] = { cachePriming = { numThreads = 2 }, imports = { prefix = "crate" } } },
      },
      clangd = {
        cmd = {
          "clangd",
          "--background-index",
          "-j=4",
          "--completion-style=detailed",
          "--header-insertion=iwyu",
          "--clang-tidy",
          "--log=error",
        },
      },
      pyright = {
        before_init = function(_, config)
          config.settings.python.pythonPath = require "workbench.python"(config.root_dir)
        end,
        settings = {
          pyright = { disableOrganizeImports = true },
          python = {
            analysis = { autoImportCompletions = true, autoSearchPaths = true, diagnosticMode = "openFilesOnly" },
          },
        },
      },
      gopls = {
        settings = {
          gopls = {
            completeUnimported = true,
            directoryFilters = { "-node_modules", "-vendor" },
            usePlaceholders = true,
            gofumpt = true,
          },
        },
      },
      ts_ls = {
        init_options = {
          tsserver = { maxTsServerMemory = 3072 },
          preferences = { includeCompletionsForModuleExports = true, includeCompletionsForImportStatements = true },
        },
      },
      jdtls = {
        init_options = {
          bundles = vim.fn.glob(
            vim.fn.stdpath "data" .. "/mason/share/java-debug-adapter/com.microsoft.java.debug.plugin.jar",
            false,
            true
          ),
        },
        root_dir = function(buf, start)
          local root = vim.fs.root(buf, { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts", ".git" })
            or vim.fs.root(buf, { "pom.xml", "build.gradle", "build.gradle.kts", "build.xml" })
          start(root or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
        end,
        -- Separate Java workspaces even for two repositories with the same basename.
        cmd = function(dispatchers, config)
          local root = config.root_dir or vim.fn.getcwd()
          local data = vim.fn.stdpath "cache" .. "/jdtls/workspace/" .. vim.fn.sha256(root):sub(1, 16)
          return vim.lsp.rpc.start({ "jdtls", "-data", data }, dispatchers, { cwd = root })
        end,
      },
    },
    on_attach = function(client)
      if client.name == "ruff" then client.server_capabilities.hoverProvider = false end
    end,
  },
}
