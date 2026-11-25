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

-- Menu de atalhos: aperte Espaço (leader) e espere para ver as opções
require("which-key").setup({
	delay = 400,
	spec = {
		{ "<leader>a", group = "Claude Code" },
		{ "<leader>b", group = "Buffers" },
		{ "<leader>c", group = "Código (LSP)" },
		{ "<leader>d", group = "Diff / apagar sem copiar" },
		{ "<leader>g", group = "Git" },
		{ "<leader>u", group = "UI" },
		{ "<leader>y", group = "Copiar caminho" },
		{ "g", group = "Ir para" },
		{ "s", group = "Janelas" },
		{ "t", group = "Abas" },
		{ ";", group = "Pickers" },
	},
})

-- Claude Code: integração com o editor (seleção, arquivos e diffs).
-- O Claude roda num terminal SEPARADO (provider "none"), como recomenda o artigo; o
-- plugin só sobe o servidor local e o Claude se conecta a ele (`claude --ide` ou `/ide`).
require("claudecode").setup({
	terminal = { provider = "none" },
})
