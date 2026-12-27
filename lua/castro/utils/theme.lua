local M = {}

local state_file = vim.fn.stdpath("data") .. "/theme"

M.themes = {
	{ name = "solarized-osaka", scheme = "solarized-osaka" },
	{ name = "monochrome dark", scheme = "monochrome-dark", background = "dark" },
	{ name = "monochrome light", scheme = "monochrome-light", background = "light" },
	{ name = "min dark", scheme = "min-dark", background = "dark" },
	{ name = "min light", scheme = "min-light", background = "light" },
	{ name = "kanagawa wave", scheme = "kanagawa-wave", background = "dark" },
	{ name = "kanagawa dragon", scheme = "kanagawa-dragon", background = "dark" },
	{ name = "kanagawa lotus", scheme = "kanagawa-lotus", background = "light" },
	{ name = "gruvbox dark soft", scheme = "gruvbox", background = "dark", contrast = "soft" },
	{ name = "gruvbox dark medium", scheme = "gruvbox", background = "dark", contrast = "" },
	{ name = "gruvbox dark hard", scheme = "gruvbox", background = "dark", contrast = "hard" },
	{ name = "gruvbox light soft", scheme = "gruvbox", background = "light", contrast = "soft" },
	{ name = "gruvbox light medium", scheme = "gruvbox", background = "light", contrast = "" },
	{ name = "gruvbox light hard", scheme = "gruvbox", background = "light", contrast = "hard" },
	{ name = "dracula", scheme = "dracula", background = "dark" },
	{ name = "dracula soft", scheme = "dracula-soft", background = "dark" },
	{ name = "coal", scheme = "coal", background = "dark" },
	{ name = "tokyonight night", scheme = "tokyonight-night", background = "dark" },
	{ name = "tokyonight storm", scheme = "tokyonight-storm", background = "dark" },
	{ name = "tokyonight moon", scheme = "tokyonight-moon", background = "dark" },
	{ name = "tokyonight day", scheme = "tokyonight-day", background = "light" },
	{ name = "catppuccin mocha", scheme = "catppuccin-mocha", background = "dark" },
	{ name = "catppuccin macchiato", scheme = "catppuccin-macchiato", background = "dark" },
	{ name = "catppuccin frappe", scheme = "catppuccin-frappe", background = "dark" },
	{ name = "catppuccin latte", scheme = "catppuccin-latte", background = "light" },
	{ name = "rose pine", scheme = "rose-pine-main", background = "dark" },
	{ name = "rose pine moon", scheme = "rose-pine-moon", background = "dark" },
	{ name = "rose pine dawn", scheme = "rose-pine-dawn", background = "light" },
	{ name = "nightfox", scheme = "nightfox", background = "dark" },
	{ name = "duskfox", scheme = "duskfox", background = "dark" },
	{ name = "nordfox", scheme = "nordfox", background = "dark" },
	{ name = "terafox", scheme = "terafox", background = "dark" },
	{ name = "carbonfox", scheme = "carbonfox", background = "dark" },
	{ name = "dayfox", scheme = "dayfox", background = "light" },
	{ name = "dawnfox", scheme = "dawnfox", background = "light" },
	{ name = "matte black", scheme = "matteblack", background = "dark" },
}

local default = "solarized-osaka"

-- Nos temas escuros o editor não pinta fundo: fica o do terminal, com a mesma transparência.
-- Menus flutuantes, seleção e linha do cursor continuam com cor própria.
local see_through = {
	"Normal", "NormalNC", "SignColumn", "LineNr", "CursorLineNr", "EndOfBuffer", "FoldColumn",
	"WinSeparator", "MsgArea", "StatusLine", "StatusLineNC", "TabLineFill",
}

-- sobre o vidro, os cinzas pensados para fundo preto somem
local readable = {
	LineNr = { fg = "#a8a8a8" },
	LineNrAbove = { fg = "#a8a8a8" },
	LineNrBelow = { fg = "#a8a8a8" },
	CursorLineNr = { fg = "#ffb53f", bold = true },
	-- mais clara que o fundo: com a transparência do terminal vira um realce de vidro
	CursorLine = { bg = "#484848" },
	Comment = { fg = "#b4b4b4", italic = true },
	-- no buscador: a pasta antes do nome do arquivo (arquivos ocultos e ignorados também)
	SnacksPickerDir = { fg = "#a8a8a8" },
	SnacksPickerPathHidden = { fg = "#a8a8a8" },
	SnacksPickerPathIgnored = { fg = "#8c8c8c" },
}

local function clear_backgrounds()
	if vim.o.background ~= "dark" then
		return
	end
	local groups = vim.list_extend({}, see_through)
	-- o meio da statusline (seções c e x do lualine)
	for _, prefix in ipairs({ "lualine_c", "lualine_x" }) do
		vim.list_extend(groups, vim.fn.getcompletion(prefix, "highlight"))
	end
	for _, name in ipairs(groups) do
		local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
		hl.bg, hl.ctermbg = nil, nil
		vim.api.nvim_set_hl(0, name, hl)
	end
	for name, hl in pairs(readable) do
		vim.api.nvim_set_hl(0, name, hl)
	end
end

-- agendado: o lualine e a tabline refazem as cores deles no mesmo evento
vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
	group = vim.api.nvim_create_augroup("castro_see_through", { clear = true }),
	callback = function()
		vim.schedule(clear_backgrounds)
	end,
})

function M.apply(theme)
	if theme.scheme == "gruvbox" then
		require("gruvbox").setup({
			-- No claro o Neovim precisa pintar o fundo, senão fica o do terminal (escuro)
			transparent_mode = theme.background == "dark",
			contrast = theme.contrast,
		})
	end
	-- O 'background' precisa estar certo antes do :colorscheme (afeta plugins e o auto-tema)
	if theme.background then
		vim.o.background = theme.background
	end
	vim.cmd.colorscheme(theme.scheme)
end

local function find(name)
	for _, t in ipairs(M.themes) do
		if t.name == name then
			return t
		end
	end
end

function M.save(name)
	pcall(vim.fn.writefile, { name }, state_file)
end

function M.load()
	local ok, lines = pcall(vim.fn.readfile, state_file)
	local theme = ok and find(lines[1] or "") or nil
	M.apply(theme or find(default))
end

function M.select()
	vim.ui.select(M.themes, {
		prompt = "Tema",
		format_item = function(t)
			return t.name
		end,
	}, function(choice)
		if choice then
			M.apply(choice)
			M.save(choice.name)
		end
	end)
end

return M
