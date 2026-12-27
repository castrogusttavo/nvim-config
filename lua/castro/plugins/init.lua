local function gh(x)
	return "https://github.com/" .. x
end

-- Atualiza os parsers do Treesitter quando o plugin é instalado ou atualizado
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	-- Editor
	{ src = gh("nvim-treesitter/nvim-treesitter") },
	{ src = gh("mks-h/treesitter-autoinstall.nvim") },
	{ src = gh("folke/todo-comments.nvim") },
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("^1") },
	{ src = gh("nvim-mini/mini.pairs") },
	{ src = gh("stevearc/conform.nvim") },
	{ src = gh("lewis6991/gitsigns.nvim") },
	{ src = gh("craftzdog/mini.diff"), version = "feat/grouping" },
	{ src = gh("esmuellert/codediff.nvim") },
	{ src = gh("linrongbin16/gitlinker.nvim") },
	{ src = gh("brenoprata10/nvim-highlight-colors") },
	-- Util
	{ src = gh("folke/snacks.nvim") },
	{ src = gh("folke/which-key.nvim") },
	{ src = gh("stevearc/oil.nvim") },
	{ src = gh("coder/claudecode.nvim") },
	{ src = gh("rachartier/tiny-cmdline.nvim") },
	-- LSP
	{ src = gh("neovim/nvim-lspconfig") },
	{ src = gh("mason-org/mason.nvim") },
	{ src = gh("WhoIsSethDaniel/mason-tool-installer.nvim") },
	-- UI
	{ src = gh("craftzdog/solarized-osaka.nvim") },
	{ src = gh("ellisonleao/gruvbox.nvim") },
	{ src = gh("rebelot/kanagawa.nvim") },
	{ src = gh("Mofiqul/dracula.nvim") },
	{ src = gh("cranberry-clockworks/coal.nvim") },
	{ src = gh("folke/tokyonight.nvim") },
	{ src = gh("catppuccin/nvim"), name = "catppuccin" },
	{ src = gh("rose-pine/neovim"), name = "rose-pine" },
	{ src = gh("EdenEast/nightfox.nvim") },
	{ src = gh("tahayvr/matteblack.nvim") },
	{ src = gh("nvim-mini/mini.icons") },
	{ src = gh("nvim-lualine/lualine.nvim") },
	{ src = gh("b0o/incline.nvim") },
})

require("castro.plugins.ui")
require("castro.plugins.treesitter")
require("castro.plugins.editor")
require("castro.plugins.lsp")
require("castro.plugins.util")
require("castro.plugins.keymaps")
