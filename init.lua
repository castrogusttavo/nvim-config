if vim.loader then
	vim.loader.enable()
end

require("castro.config.options")
require("castro.config.keymaps")
require("castro.config.autocmds")
require("castro.config.commands")
require("castro.config.workarounds")
require("castro.plugins")
