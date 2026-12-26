-- Mason registers Prettier. StyLua and Ruff already run as LSP servers,
-- and bash-language-server invokes ShellCheck directly.
return {
  "jay-babu/mason-null-ls.nvim",
  opts = {
    handlers = {
      shellcheck = function() end,
      ruff_format = function() end,
      stylua = function() end,
      prettier = function()
        local null_ls = require "null-ls"
        null_ls.register(null_ls.builtins.formatting.prettier.with { extra_filetypes = { "yaml.docker-compose" } })
      end,
      shfmt = function()
        local null_ls = require "null-ls"
        null_ls.register(null_ls.builtins.formatting.shfmt.with { filetypes = { "sh", "bash" } })
      end,
    },
  },
}
