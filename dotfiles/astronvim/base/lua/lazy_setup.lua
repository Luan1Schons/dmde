local config_path = vim.fn.stdpath("config")

local specs = {
  {
    "AstroNvim/AstroNvim",
    version = "^4",
    import = "astronvim.plugins",
  },
  { import = "community" },
  { import = "plugins" },
}

local sp_path = config_path .. "/lua/stack_plugins"
if vim.fn.isdirectory(sp_path) == 1 then
  local lua_files = vim.fn.glob(sp_path .. "/*.lua", false, true)
  if #lua_files > 0 then
    table.insert(specs, { import = "stack_plugins" })
  end
end

require("lazy").setup(specs, {
  install = { colorscheme = { "astrodark", "habamax" } },
  ui = { backdrop = 100 },
})
