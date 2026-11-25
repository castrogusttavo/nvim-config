local ignore = require("castro.utils.ignore")

-- Explorador de arquivos
local always_hidden = {}
for _, d in ipairs(ignore.dirs) do
	always_hidden[d] = true
end

require("oil").setup({
	columns = {
		"icon",
		{ "permissions", highlight = "Type" },
		{ "size", highlight = "String" },
		{ "mtime", highlight = "Keyword" },
	},
	keymaps = {
		["h"] = { "actions.parent", mode = "n" },
		["q"] = { "actions.close", mode = "n" },
	},
	view_options = {
		show_hidden = true,
		-- Pastas de dependências, build e cache nunca aparecem
		is_always_hidden = function(name)
			return always_hidden[name] == true
		end,
	},
	float = {
		border = "rounded",
		win_options = { winblend = 0 },
		max_width = 200,
	},
	preview_win = {
		update_on_cursor_moved = true,
		-- Arquivos grandes (lockfiles, .tsbuildinfo, minificados) travam o Neovim por
		-- vários segundos no preview; acima de 100 KB só abre com Enter.
		disable_preview = function(filename)
			local stat = vim.uv.fs_stat(filename)
			return stat ~= nil and stat.type == "file" and stat.size > 100 * 1024
		end,
	},
	lsp_file_methods = {
		enabled = true,
		timeout_ms = 1000,
		autosave_changes = true,
	},
})

-- GitHub Copilot (autentique uma vez com :Copilot auth)
require("copilot").setup({
	suggestion = {
		auto_trigger = true,
		keymap = {
			accept = "<C-l>",
			accept_word = "<M-l>",
			accept_line = "<M-S-l>",
			next = "<M-]>",
			prev = "<M-[>",
			dismiss = "<C-]>",
		},
	},
	filetypes = {
		markdown = true,
		help = true,
	},
})
