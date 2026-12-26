-- Local SDKs belong to this Neovim installation. Leave the login shell alone.
local sdk = vim.fn.stdpath "data" .. "/sdk"
local function prepend(path) vim.env.PATH = path .. (vim.fn.has "win32" == 1 and ";" or ":") .. vim.env.PATH end
if vim.fn.isdirectory(sdk .. "/bin") == 1 then prepend(sdk .. "/bin") end
if vim.fn.isdirectory(sdk .. "/node/node_modules/.bin") == 1 then prepend(sdk .. "/node/node_modules/.bin") end
if vim.fn.executable(sdk .. "/dotnet/dotnet") == 1 then
  vim.env.DOTNET_ROOT = sdk .. "/dotnet"
  prepend(vim.env.DOTNET_ROOT)
end
if vim.fn.executable(sdk .. "/jdk/bin/javac") == 1 then
  vim.env.JAVA_HOME = sdk .. "/jdk"
  prepend(vim.env.JAVA_HOME .. "/bin")
end
-- The Eclipse milestone is available even when Mason's snapshot expires.
local local_jdtls = vim.fn.executable(sdk .. "/jdtls/bin/jdtls") == 1
if local_jdtls then prepend(sdk .. "/jdtls/bin") end
return { local_jdtls = local_jdtls }
