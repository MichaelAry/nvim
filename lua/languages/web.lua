-- JavaScript and TypeScript LSP tuning plus Tailwind and Emmet support.
local ts_preferences = {
  includeCompletionsForModuleExports = true,
  includeCompletionsForImportStatements = true,
  includeCompletionsWithSnippetText = true,
  includeCompletionsWithInsertText = true,
  includeAutomaticOptionalChainCompletions = true,
  includeCompletionsWithClassMemberSnippets = true,
  includeCompletionsWithObjectLiteralMethodSnippets = true,
  useLabelDetailsInCompletionEntries = true,
  allowIncompleteCompletions = true,
  allowTextChangesInNewFiles = true,
  jsxAttributeCompletionStyle = "auto",
  displayPartsForJSDoc = true,
  generateReturnInDocTemplate = true,
  importModuleSpecifierPreference = "shortest",
  importModuleSpecifierEnding = "auto",
  preferTypeOnlyAutoImports = true,
  providePrefixAndSuffixTextForRename = true,
  includePackageJsonAutoImports = "auto",
  maximumHoverLength = 2000,
}

local ts_settings = {
  completions = { completeFunctionCalls = true },
  inlayHints = {
    includeInlayParameterNameHints = "literals",
    includeInlayParameterNameHintsWhenArgumentMatchesName = false,
    includeInlayFunctionParameterTypeHints = false,
    includeInlayVariableTypeHints = false,
    includeInlayPropertyDeclarationTypeHints = false,
    includeInlayFunctionLikeReturnTypeHints = false,
    includeInlayEnumMemberValueHints = false,
  },
  implicitProjectConfiguration = {
    checkJs = false,
    target = "ES2022",
    module = "ESNext",
    strictFunctionTypes = true,
    strictNullChecks = true,
  },
}

return {
  parsers = { "html", "css", "javascript", "jsdoc", "typescript", "tsx", "json", "xml" },
  lsp = {
    ts_ls = {
      init_options = {
        hostInfo = "neovim",
        tsserver = { maxTsServerMemory = 4096, useSyntaxServer = "auto" },
        preferences = ts_preferences,
      },
      settings = {
        javascript = ts_settings,
        typescript = ts_settings,
      },
    },
    emmet_language_server = {
      root_markers = { ".git", "package.json", "index.html" },
    },
    tailwindcss = {
      settings = {
        tailwindCSS = {
          validate = true,
          lint = {
            cssConflict = "warning",
            invalidApply = "error",
            invalidScreen = "error",
            invalidVariant = "error",
            invalidConfigPath = "error",
            invalidTailwindDirective = "error",
            recommendedVariantOrder = "warning",
          },
        },
      },
    },
  },
}
