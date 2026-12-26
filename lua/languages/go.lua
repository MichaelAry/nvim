return {
  parsers = { "go", "gomod", "gosum" },
  lsp = {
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
  },
}
