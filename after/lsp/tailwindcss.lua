---@type vim.lsp.Config
return {
	settings = {
		tailwindCSS = {
			files = { exclude = require("castro.utils.ignore").globs() },
		},
	},
}
