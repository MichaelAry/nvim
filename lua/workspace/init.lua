local M = {}
local did_setup = false

function M.setup()
  if did_setup then return end
  did_setup = true
  require("workspace.images").setup()
  require("workspace.browser").setup()
  require("workspace.pdf").setup()
  require("workspace.documents").setup()
  require("workspace.latex").setup()
  require("workspace.commands").setup()
end

return M
