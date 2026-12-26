local M = {}

local function executable(path) return path and vim.fn.executable(path) == 1 end
local function exists(path) return vim.uv.fs_stat(path) ~= nil end
local function file(path) local stat = vim.uv.fs_stat(path); return stat and stat.type == "file" end

local function read_json(path)
  local ok, content = pcall(vim.fn.readfile, path)
  if not ok or not content then return {} end
  local decoded_ok, decoded = pcall(vim.json.decode, table.concat(content, "\n"))
  return decoded_ok and decoded or {}
end

local function project_root(dir)
  local marker = function(name)
    return vim.tbl_contains({
      "CMakeLists.txt",
      "Cargo.toml",
      "go.mod",
      "pom.xml",
      "build.gradle",
      "build.gradle.kts",
      "settings.gradle",
      "settings.gradle.kts",
      "Makefile",
      "makefile",
      "package.json",
      "pyproject.toml",
      "requirements.txt",
      "setup.py",
      "manage.py",
    }, name) or name:match "%.csproj$" or name:match "%.sln$" or name:match "%.slnx$"
  end
  return vim.fs.root(dir, marker)
end

local function first_existing(root, names)
  for _, name in ipairs(names) do
    if exists(root .. "/" .. name) then return name end
  end
end

local function reads_first(root, names)
  for _, name in ipairs(names) do
    if exists(root .. "/" .. name) then return root .. "/" .. name end
  end
end

local function makefile_targets(root)
  local content = vim.fn.readfile(root .. "/Makefile")
  if vim.tbl_isempty(content) then content = vim.fn.readfile(root .. "/makefile") end
  local targets = {}
  for _, line in ipairs(content) do
    local name = line:match "^(%w[%w_%-]*):"
    if name then targets[name] = true end
  end
  return targets
end

local function detect_dotnet(root)
  local projects = vim.fs.find(function(name) return name:match "%.csproj$" or name:match "%.sln$" or name:match "%.slnx$" end, {
    path = root,
    upward = false,
    type = "file",
    limit = 32,
  })
  if #projects == 0 then return nil end
  table.sort(projects)
  local target = projects[1]
  for _, path in ipairs(projects) do
    if path:match "%.csproj$" then
      target = path
      break
    end
  end
  return {
    kind = "dotnet",
    name = ".NET",
    actions = {
      build = { "dotnet", "build", target },
      run = { "dotnet", "run", "--project", target },
      test = { "dotnet", "test", target },
      clean = { "dotnet", "clean", target },
      check = { "dotnet", "build", target },
    },
  }
end

local function cargo_test(root)
  if vim.fn.executable "cargo-nextest" == 1 then return { "cargo", "nextest", "run" } end
  return { "cargo", "test" }
end

local function detect_cargo(root)
  if not exists(root .. "/Cargo.toml") then return nil end
  return {
    kind = "cargo",
    name = "Cargo",
    actions = {
      build = { "cargo", "build" },
      run = { "cargo", "run" },
      test = cargo_test(root),
      clean = { "cargo", "clean" },
      check = { "cargo", "check" },
      clippy = { "cargo", "clippy", "--all-targets" },
    },
  }
end

local function detect_go(root)
  if not exists(root .. "/go.mod") then return nil end
  return {
    kind = "go",
    name = "Go",
    actions = {
      build = { "go", "build", "./..." },
      run = { "go", "run", "./..." },
      test = { "go", "test", "./..." },
      check = { "go", "vet", "./..." },
      clean = { "go", "clean", "./..." },
    },
  }
end

local function detect_java(root)
  local maven = first_existing(root, { "pom.xml" })
  local gradle = first_existing(root, { "build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts" })
  if gradle and not maven then
    local wrapper = root .. "/gradlew"
    local cmd = executable(wrapper) and wrapper or (executable "gradle" and "gradle" or nil)
    if not cmd then return nil end
    return {
      kind = "gradle",
      name = "Gradle",
      actions = {
        build = { cmd, "build" },
        run = { cmd, "run" },
        test = { cmd, "test" },
        clean = { cmd, "clean" },
        check = { cmd, "classes" },
      },
    }
  end
  if maven then
    local wrapper = root .. "/mvnw"
    local cmd = executable(wrapper) and wrapper or (executable "mvn" and "mvn" or nil)
    if not cmd then return nil end
    return {
      kind = "maven",
      name = "Maven",
      actions = {
        build = { cmd, "-q", "-DskipTests", "package" },
        run = { cmd, "-q", "exec:java" },
        test = { cmd, "-q", "test" },
        clean = { cmd, "-q", "clean" },
        check = { cmd, "-q", "-DskipTests", "compile" },
      },
    }
  end
end

local function cmake_run_binary(root)
  local build_dir = root .. "/build"
  if not exists(build_dir) then return nil end
  local found = vim.fs.find(function(name, path)
    if not name:match "^CMakeFiles$" and path and not path:match "/CMakeFiles/" then
      local full = path .. "/" .. name
      if executable(full) and file(full) then
        local ext = name:match "%.([^%.]+)$"
        if not ext or ext == "" then return true end
      end
    end
    return false
  end, { path = build_dir, type = "file", limit = 1 })
  return found[1]
end

local function detect_cmake(root)
  if not exists(root .. "/CMakeLists.txt") then return nil end
  local build_dir = root .. "/build"
  local build_cmd = {
    "sh",
    "-c",
    string.format("cmake -S %s -B %s && cmake --build %s", vim.fn.shellescape(root), vim.fn.shellescape(build_dir), vim.fn.shellescape(build_dir)),
  }
  local binary = cmake_run_binary(root)
  return {
    kind = "cmake",
    name = "CMake",
    actions = {
      build = build_cmd,
      run = binary and { binary } or nil,
      test = { "ctest", "--test-dir", build_dir, "--output-on-failure" },
      clean = { "cmake", "--build", build_dir, "--target", "clean" },
      check = build_cmd,
      asan = {
        "sh",
        "-c",
        string.format(
          "cmake -S %s -B %s -DCMAKE_BUILD_TYPE=Debug -DCMAKE_C_FLAGS='-fsanitize=address,undefined -g' -DCMAKE_CXX_FLAGS='-fsanitize=address,undefined -g' && cmake --build %s",
          vim.fn.shellescape(root),
          vim.fn.shellescape(root .. "/build-asan"),
          vim.fn.shellescape(root .. "/build-asan")
        ),
      },
    },
  }
end

local function detect_make(root)
  if not exists(root .. "/Makefile") and not exists(root .. "/makefile") then return nil end
  local targets = makefile_targets(root)
  return {
    kind = "make",
    name = "Make",
    actions = {
      build = { "make", targets.build and "build" or nil },
      run = targets.run and { "make", "run" } or nil,
      test = targets.test and { "make", "test" } or nil,
      clean = targets.clean and { "make", "clean" } or nil,
      check = { "make", targets.check and "check" or nil },
    },
  }
end

local function package_manager(root)
  if exists(root .. "/pnpm-lock.yaml") and executable "pnpm" then return "pnpm" end
  if exists(root .. "/yarn.lock") and executable "yarn" then return "yarn" end
  if (exists(root .. "/bun.lockb") or exists(root .. "/bun.lock")) and executable "bun" then return "bun" end
  return executable "npm" and "npm" or nil
end

local function detect_node(root)
  if not exists(root .. "/package.json") then return nil end
  local pm = package_manager(root)
  if not pm then return nil end
  local scripts = read_json(root .. "/package.json").scripts or {}
  local function script(names)
    for _, name in ipairs(names) do
      if scripts[name] then return name end
    end
  end
  local run_script = script { "dev", "start", "serve" }
  local build_script = script { "build", "compile" }
  local test_script = script { "test", "test:unit" }
  local check_script = script { "typecheck", "lint", "check" }
  return {
    kind = "node",
    name = pm,
    actions = {
      build = build_script and { pm, "run", build_script } or nil,
      run = run_script and { pm, "run", run_script } or nil,
      test = test_script and { pm, "run", test_script } or nil,
      check = check_script and { pm, "run", check_script } or nil,
    },
  }
end

local function detect_python(root)
  local has_python = exists(root .. "/pyproject.toml") or exists(root .. "/requirements.txt") or exists(root .. "/setup.py") or exists(root .. "/manage.py")
  if not has_python then return nil end
  local python = require("workbench.python")(root)
  local ruff = executable "ruff" and "ruff" or nil
  local main = first_existing(root, { "manage.py", "main.py", "app.py", "__main__.py" })
  local run
  if main == "manage.py" then
    run = { python, "manage.py", "runserver" }
  elseif main then
    run = { python, main }
  end
  return {
    kind = "python",
    name = "Python",
    actions = {
      build = ruff and { ruff, "check", "." } or { python, "-m", "compileall", "-q", "." },
      run = run,
      test = { python, "-m", "pytest" },
      check = ruff and { ruff, "check", "." } or { python, "-m", "compileall", "-q", "." },
    },
  }
end

function M.detect(dir)
  local file_path = vim.api.nvim_buf_get_name(0)
  dir = dir or (file_path ~= "" and vim.fs.dirname(file_path) or vim.fn.getcwd())
  local root = project_root(dir)
  if not root then return nil end
  local project = detect_dotnet(root)
    or detect_cargo(root)
    or detect_go(root)
    or detect_java(root)
    or detect_cmake(root)
    or detect_make(root)
    or detect_node(root)
    or detect_python(root)
  if not project then return nil end
  project.root = root
  -- Remove nil entries from actions because { "make", nil } yields an invalid command.
  for action, cmd in pairs(project.actions) do
    if type(cmd) == "table" then
      local filtered = {}
      for _, item in ipairs(cmd) do filtered[#filtered + 1] = item end
      project.actions[action] = #filtered > 0 and filtered or nil
    end
  end
  if project.actions.run and project.actions.run[1] ~= nil then
    -- no-op; keeps LuaLS happy about optional table values
  end
  return project
end

function M.actions(project)
  local result = {}
  for _, action in ipairs { "run", "build", "check", "test", "clean", "clippy", "asan" } do
    if project.actions[action] then result[#result + 1] = action end
  end
  return result
end

function M.start(action, opts)
  opts = opts or {}
  local project = M.detect(opts.dir)
  if not project then
    if action == "run" or action == "build" or action == "check" then
      return require("workbench.run").run_file { build = action == "build" or action == "check" }
    end
    return vim.notify("No project or file found to run", vim.log.levels.WARN)
  end
  local cmd = project.actions[action]
  if not cmd then
    local names = { run = "run", build = "build", check = "check", test = "test", clean = "clean", clippy = "clippy", asan = "ASan/UBSan" }
    return vim.notify("Action is not configured for project " .. project.name .. ": " .. (names[action] or action), vim.log.levels.WARN)
  end
  if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 0 then
    return vim.notify("Command not found: " .. cmd[1], vim.log.levels.WARN)
  end
  local root = opts.dir or project.root
  if opts.args and #opts.args > 0 then
    if type(cmd) == "table" then
      local extended = vim.deepcopy(cmd)
      for _, arg in ipairs(opts.args) do extended[#extended + 1] = arg end
      cmd = extended
    else
      cmd = cmd .. " " .. table.concat(vim.tbl_map(vim.fn.shellescape, opts.args), " ")
    end
  end
  local title = project.name .. ": " .. action
  return require("workbench.run").task(title, cmd, root)
end

function M.run() M.start "run" end
function M.build() M.start "build" end
function M.check() M.start "check" end
function M.test() M.start "test" end
function M.clean() M.start "clean" end
function M.clippy() M.start "clippy" end

function M.run_with_args()
  local project = M.detect()
  local value = vim.fn.input "Arguments: "
  local args = value ~= "" and vim.split(vim.trim(value), "%s+", { trimempty = true }) or {}
  if project and project.actions.run then
    return M.start("run", { args = args })
  end
  return require("workbench.run").run_file { build = false, args = args }
end

function M.describe(dir)
  local project = M.detect(dir)
  if not project then return "Project not detected; running the current file is still available." end
  local actions = table.concat(M.actions(project), ", ")
  return string.format("Project: %s (%s)\nDirectory: %s\nActions: %s", project.name, project.kind, project.root, actions)
end

function M.setup()
  vim.api.nvim_create_user_command("RunProject", function() M.run() end, { desc = "Run current project" })
  vim.api.nvim_create_user_command("BuildProject", function() M.build() end, { desc = "Build current project" })
  vim.api.nvim_create_user_command("CheckProject", function() M.check() end, { desc = "Check current project" })
  vim.api.nvim_create_user_command("TestProject", function() M.test() end, { desc = "Test current project" })
  vim.api.nvim_create_user_command("CleanProject", function() M.clean() end, { desc = "Clean current project" })
  vim.api.nvim_create_user_command("ProjectInfo", function()
    vim.notify(M.describe(), vim.log.levels.INFO, { title = "ProjectInfo" })
  end, { desc = "Show detected project information" })
end

return M
