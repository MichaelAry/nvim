local M = {}

local function state_path() return vim.fn.stdpath "state" .. "/projects.json" end

local function load_state()
  local path = state_path()
  if vim.uv.fs_stat(path) then
    local ok, content = pcall(vim.fn.readfile, path)
    if ok and content then
      local decoded_ok, decoded = pcall(vim.json.decode, table.concat(content, "\n"))
      if decoded_ok and type(decoded) == "table" then
        decoded.recent = decoded.recent or {}
        decoded.favorites = decoded.favorites or {}
        return decoded
      end
    end
  end
  return { recent = {}, favorites = {} }
end

local function save_state(state)
  local path = state_path()
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  local ok, encoded = pcall(vim.json.encode, state)
  if ok then vim.fn.writefile({ encoded }, path) end
end

function M.root(dir)
  dir = dir or (vim.api.nvim_buf_get_name(0) ~= "" and vim.fs.dirname(vim.api.nvim_buf_get_name(0)) or vim.fn.getcwd())
  local root = vim.fs.root(dir, { ".git", "Cargo.toml", "go.mod", "package.json", "pyproject.toml", "pom.xml", "build.gradle", "build.gradle.kts", "CMakeLists.txt", "Makefile" })
  if not root then
    local project = require("workbench.build").detect(dir)
    root = project and project.root
  end
  return root or vim.fn.getcwd()
end

local function remember(root)
  if not root or root == "" then return end
  local state = load_state()
  local recent = { root }
  for _, path in ipairs(state.recent) do
    if path ~= root and #recent < 20 then recent[#recent + 1] = path end
  end
  state.recent = recent
  save_state(state)
end

function M.record()
  local root = M.root()
  if root and root ~= vim.env.HOME then remember(root) end
end

function M.is_favorite(root)
  root = root or M.root()
  for _, path in ipairs(load_state().favorites) do
    if path == root then return true end
  end
  return false
end

function M.set_favorite(root, value)
  root = root or M.root()
  local state = load_state()
  local index
  for i, path in ipairs(state.favorites) do
    if path == root then
      index = i
      break
    end
  end
  if value and not index then
    state.favorites[#state.favorites + 1] = root
  elseif not value and index then
    table.remove(state.favorites, index)
  else
    return
  end
  save_state(state)
  vim.notify((value and "Project added to favorites: " or "Project removed from favorites: ") .. root, vim.log.levels.INFO, { title = "Projects" })
end

function M.toggle_favorite()
  M.set_favorite(M.root(), not M.is_favorite())
end

function M.add_favorite() M.set_favorite(M.root(), true) end
function M.remove_favorite() M.set_favorite(M.root(), false) end

function M.switch(root)
  if not root or root == "" then return end
  remember(root)
  vim.cmd("cd " .. vim.fn.fnameescape(root))
  vim.notify("Project: " .. root, vim.log.levels.INFO, { title = "Projects" })
end

function M.pick()
  require("snacks").picker.projects()
end

function M.recent()
  local state = load_state()
  local values = {}
  for _, path in ipairs(state.favorites) do values[#values + 1] = path end
  for _, path in ipairs(state.recent) do
    if not vim.tbl_contains(values, path) then values[#values + 1] = path end
  end
  if #values == 0 then return vim.notify("No recent projects", vim.log.levels.INFO) end
  vim.ui.select(values, {
    prompt = "Select a project",
    format_item = function(item)
      return (M.is_favorite(item) and "★ " or "  ") .. item
    end,
  }, function(choice)
    if choice then M.switch(choice) end
  end)
end

function M.save_session()
  local root = vim.uv.cwd()
  local ok, resession = pcall(require, "resession")
  if not ok then return vim.notify("resession is unavailable", vim.log.levels.WARN) end
  resession.save(root, { dir = "dirsession" })
  vim.notify("Project session saved: " .. root, vim.log.levels.INFO, { title = "Projects" })
end

function M.close()
  vim.cmd "confirm qall"
end

function M.info()
  local root = M.root()
  local branch = ""
  local result = vim.system({ "git", "-C", root, "branch", "--show-current" }, { text = true }):wait()
  if result.code == 0 then branch = vim.trim(result.stdout or "") end
  local project = require("workbench.build").detect(root)
  local lines = {
    "Project: " .. root,
    "Favorite: " .. (M.is_favorite(root) and "yes" or "no"),
  }
  if branch ~= "" then lines[#lines + 1] = "Git branch: " .. branch end
  if project then
    lines[#lines + 1] = "Type: " .. project.name .. " (" .. project.kind .. ")"
    lines[#lines + 1] = "Actions: " .. table.concat(require("workbench.build").actions(project), ", ")
  else
    lines[#lines + 1] = "Type: not detected (running the current file is still available)"
  end
  return table.concat(lines, "\n")
end

function M.terminal()
  local root = M.root()
  local ok, terminal = pcall(require, "toggleterm.terminal")
  if not ok then return vim.notify("ToggleTerm is unavailable", vim.log.levels.WARN) end
  terminal.Terminal:new({ dir = root, direction = "float", hidden = true }):toggle()
end

function M.setup()
  local group = vim.api.nvim_create_augroup("WorkbenchProjects", { clear = true })
  vim.api.nvim_create_autocmd("VimEnter", {
    group = group,
    once = true,
    callback = function() vim.schedule(M.record) end,
  })
  vim.api.nvim_create_user_command("ProjectPick", function() M.pick() end, { desc = "Pick a project" })
  vim.api.nvim_create_user_command("ProjectRecent", function() M.recent() end, { desc = "Choose a recent project" })
  vim.api.nvim_create_user_command("ProjectFavorite", function() M.toggle_favorite() end, { desc = "Toggle favorite project" })
  vim.api.nvim_create_user_command("ProjectSaveSession", function() M.save_session() end, { desc = "Save project session" })
  vim.api.nvim_create_user_command("ProjectClose", function() M.close() end, { desc = "Close current project" })
  vim.api.nvim_create_user_command("ProjectTerminal", function() M.terminal() end, { desc = "Open project terminal" })
end

return M
