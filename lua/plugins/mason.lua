local cfg = require "config"
local tools = require("core.profiles").tools()
local toolchains = require "core.toolchains"

-- Mason's JDT LS is only needed when the local Eclipse milestone is absent.
if not toolchains.local_jdtls and vim.tbl_contains(tools, "java-debug-adapter") then table.insert(tools, "jdtls") end

return {
  "WhoIsSethDaniel/mason-tool-installer.nvim",
  opts = {
    ensure_installed = tools,
    auto_update = false,
    start_delay = 2500,
    debounce_hours = 12,
  },
}
