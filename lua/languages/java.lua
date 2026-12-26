return {
  parsers = { "java" },
  lsp = {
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
}
