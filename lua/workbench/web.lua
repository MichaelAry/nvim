local M = {}

local state = {}

local function executable(name) return vim.fn.executable(name) == 1 end
local function exists(path) return vim.uv.fs_stat(path) ~= nil end

local function read_json(path)
  local ok, content = pcall(vim.fn.readfile, path)
  if not ok or not content then return {} end
  local decoded_ok, decoded = pcall(vim.json.decode, table.concat(content, "\n"))
  return decoded_ok and decoded or {}
end

local function package_manager(root)
  if exists(root .. "/pnpm-lock.yaml") and executable "pnpm" then return "pnpm" end
  if exists(root .. "/yarn.lock") and executable "yarn" then return "yarn" end
  if (exists(root .. "/bun.lockb") or exists(root .. "/bun.lock")) and executable "bun" then return "bun" end
  return executable "npm" and "npm" or nil
end

local function script_port(script)
  if type(script) ~= "string" then return nil end
  return tonumber(script:match "%-%-port[= ]+(%d+)") or tonumber(script:match "PORT=(%d+)")
end

local function project_server(root)
  if not exists(root .. "/package.json") then return nil end
  local package = read_json(root .. "/package.json")
  local scripts = package.scripts
  if type(scripts) ~= "table" then return nil end
  local script_name
  for _, name in ipairs { "dev", "start", "serve" } do
    if type(scripts[name]) == "string" then
      script_name = name
      break
    end
  end
  local pm = package_manager(root)
  if not script_name or not pm then return nil end

  local dependencies = {}
  for _, group in ipairs { package.dependencies, package.devDependencies } do
    if type(group) == "table" then
      for name in pairs(group) do dependencies[name] = true end
    end
  end

  local port
  if dependencies.vite then
    port = 5173
  elseif dependencies.next then
    port = 3000
  elseif dependencies.astro then
    port = 4321
  elseif dependencies["react-scripts"] then
    port = 3000
  elseif dependencies["webpack-dev-server"] or dependencies.webpack then
    port = 8080
  else
    port = 3000
  end
  port = script_port(scripts[script_name]) or port
  return { pm .. " run " .. script_name, { pm, "run", script_name }, port }
end

local function can_bind(port)
  local server = vim.uv.new_tcp()
  if not server then return false end
  local ok = pcall(server.bind, server, "127.0.0.1", port)
  pcall(server.close, server)
  return ok
end

local function free_port(preferred)
  for port = preferred, preferred + 20 do
    if can_bind(port) then return port end
  end
  return preferred
end

local function stop_timer()
  if state.timer then
    local timer = state.timer
    state.timer = nil
    if not timer:is_closing() then
      timer:stop()
      timer:close()
    end
  end
end

local function port_open(port, callback)
  local socket = vim.uv.new_tcp()
  if not socket then return callback(false) end
  local finished = false
  socket:connect("127.0.0.1", port, function(err)
    if finished then return end
    finished = true
    pcall(socket.close, socket)
    callback(err == nil)
  end)
end

local function wait_for_server(port, url, root)
  local timer = vim.uv.new_timer()
  local deadline = vim.uv.now() + 15000
  state.timer = timer
  timer:start(0, 180, function()
    if state.timer ~= timer then return end
    if not state.job then
      stop_timer()
      return
    end
    port_open(port, function(open)
      if state.timer ~= timer then return end
      if open then
        stop_timer()
        vim.schedule(function()
          if state.job and state.url == url then
            vim.ui.open(url)
            vim.notify("Preview: " .. url .. " (" .. root .. ")", vim.log.levels.INFO, { title = "Web preview" })
          end
        end)
      elseif vim.uv.now() >= deadline then
        stop_timer()
        vim.schedule(function()
          if state.job then
            M.stop()
            vim.notify("Preview server did not become ready: " .. url, vim.log.levels.WARN, { title = "Web preview" })
          end
        end)
      end
    end)
  end)
end

local function stop_server(notify)
  stop_timer()
  local job = state.job
  state.job, state.url, state.root = nil, nil, nil
  if job then
    pcall(vim.fn.jobstop, job)
    if notify then vim.notify("Preview server stopped", vim.log.levels.INFO, { title = "Web preview" }) end
  elseif notify then
    vim.notify("No preview server is running", vim.log.levels.INFO, { title = "Web preview" })
  end
end

function M.start(opts)
  opts = opts or {}
  if state.job then
    return vim.notify("Preview is already running: " .. (state.url or ""), vim.log.levels.INFO, { title = "Web preview" })
  end

  local projects = require "workbench.projects"
  local root = opts.root or projects.root()
  local port, url, mode, command

  local project = project_server(root)
  if project then
    port, command, mode = project[3], project[2], project[1]
    url = "http://127.0.0.1:" .. port
  else
    port = free_port(opts.port or 5500)
    url = "http://127.0.0.1:" .. port
    if executable "live-server" then
      command = { "live-server", "--port=" .. port, "--no-browser", root }
      mode = "live-server"
    elseif executable "npx" then
      command = { "npx", "--yes", "live-server", "--port=" .. port, "--no-browser", root }
      mode = "live-server"
    elseif executable "python3" then
      command = { "python3", "-m", "http.server", tostring(port), "--directory", root }
      mode = "python http.server (no live reload)"
    else
      return vim.notify("Neither a project dev server, live-server, npx nor python3 was found", vim.log.levels.WARN, {
        title = "Web preview",
      })
    end
  end

  local job = vim.fn.jobstart(command, {
    cwd = root,
    on_exit = function(job_id, code)
      vim.schedule(function()
        if state.job ~= job_id then return end
        state.job, state.url, state.root = nil, nil, nil
        stop_timer()
        vim.notify(
          "Preview server exited" .. (code ~= 0 and (" with code " .. code) or ""),
          code == 0 and vim.log.levels.INFO or vim.log.levels.WARN,
          { title = "Web preview" }
        )
      end)
    end,
  })
  if job <= 0 then
    return vim.notify("Failed to start preview server", vim.log.levels.ERROR, { title = "Web preview" })
  end

  state.job, state.url, state.root = job, url, root
  vim.notify("Starting preview (" .. mode .. "): " .. url, vim.log.levels.INFO, { title = "Web preview" })
  wait_for_server(port, url, root)
end

function M.stop() stop_server(true) end

function M.open()
  if not state.url then
    return vim.notify("No preview server is running", vim.log.levels.INFO, { title = "Web preview" })
  end
  vim.ui.open(state.url)
end

function M.restart()
  if not state.job then return M.start() end
  stop_server(false)
  vim.defer_fn(function() M.start() end, 200)
end

function M.setup()
  vim.api.nvim_create_user_command("WebPreview", function() M.start() end, { desc = "Start web preview" })
  vim.api.nvim_create_user_command("WebPreviewStop", function() M.stop() end, { desc = "Stop web preview" })
  vim.api.nvim_create_user_command("WebPreviewOpen", function() M.open() end, { desc = "Open web preview in browser" })
  vim.api.nvim_create_user_command("WebPreviewRestart", function() M.restart() end, { desc = "Restart web preview" })
  vim.api.nvim_create_autocmd("VimLeavePre", { callback = function() stop_server(false) end })
end

return M
