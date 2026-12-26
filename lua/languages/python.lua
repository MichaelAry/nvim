return {
  parsers = { "python" },
  lsp = {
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
  },
}
