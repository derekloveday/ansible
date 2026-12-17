local installs = {}
local installed = {}
local notifications = {}
local highlighted = {}
local install_dir

package.preload["nvim-treesitter"] = function()
  return {
    setup = function(options) install_dir = options.install_dir end,
    get_installed = function() return installed end,
    install = function(languages, options)
      local request = { languages = languages, options = options }
      installs[#installs + 1] = request
      return {
        await = function(_, callback) request.finish = callback end,
      }
    end,
  }
end
package.preload["nvim-treesitter.parsers"] = function()
  return { lua = {}, templ = {} }
end
vim.treesitter.query.get = function() return {} end
vim.treesitter.start = function(buf, lang) highlighted[buf] = lang end
vim.notify = function(message, level)
  notifications[#notifications + 1] = { message, level }
end

dofile("roles/neovim/files/lua/plugins/treesitter.lua").config()
assert(install_dir == vim.fs.joinpath(vim.fn.stdpath("data"), "site"))
assert(vim.uv.fs_stat(install_dir))
assert(require("nvim-treesitter.parsers").tmux)
assert(#installs == 1 and vim.list_contains(installs[1].languages, "lua"))
assert(installs[1].options.force and installs[1].options.max_jobs == 4)

vim.bo.filetype = "lua"
vim.cmd("doautocmd FileType lua")
assert(#installs == 1, "An in-progress parser should not be installed twice")
installed = { "lua" }
installs[1].finish(nil, true)
assert(vim.wait(1000, function() return highlighted[vim.api.nvim_get_current_buf()] == "lua" end))
assert(vim.bo.indentexpr == "v:lua.require'nvim-treesitter'.indentexpr()")
assert(vim.fn.maparg("<C-n>", "n") ~= "")

vim.bo.filetype = "templ"
assert(#installs == 2 and installs[2].languages[1] == "templ")
installs[2].finish(nil, false)
assert(vim.wait(1000, function() return #notifications == 1 end))
assert(notifications[1][2] == vim.log.levels.ERROR)
assert(notifications[1][1]:find(":TSLog", 1, true))
print("Treesitter configuration tests passed")
vim.cmd("qa!")
