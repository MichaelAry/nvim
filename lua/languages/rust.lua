return {
  parsers = { "rust" },
  lsp = {
    rust_analyzer = {
      settings = { ["rust-analyzer"] = { cachePriming = { numThreads = 2 }, imports = { prefix = "crate" } } },
    },
  },
}
