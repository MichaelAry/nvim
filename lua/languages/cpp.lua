return {
  parsers = { "c", "cpp" },
  lsp = {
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
  },
}
