return {
  parsers = { "html", "css", "javascript", "jsdoc", "typescript", "tsx", "json", "xml" },
  lsp = {
    ts_ls = {
      init_options = {
        tsserver = { maxTsServerMemory = 3072 },
        preferences = { includeCompletionsForModuleExports = true, includeCompletionsForImportStatements = true },
      },
    },
  },
}
