local M = {}

local state_file = vim.fn.stdpath("data") .. "/theme"

M.themes = {
	{ name = "solarized-osaka", scheme = "solarized-osaka" },
	{ name = "gruvbox dark soft", scheme = "gruvbox", background = "dark", contrast = "soft" },
	{ name = "gruvbox dark medium", scheme = "gruvbox", background = "dark", contrast = "" },
	{ name = "gruvbox dark hard", scheme = "gruvbox", background = "dark", contrast = "hard" },
	{ name = "gruvbox light soft", scheme = "gruvbox", background = "light", contrast = "soft" },
	{ name = "gruvbox light medium", scheme = "gruvbox", background = "light", contrast = "" },
	{ name = "gruvbox light hard", scheme = "gruvbox", background = "light", contrast = "hard" },
}

local default = "solarized-osaka"

function M.apply(theme)
	if theme.scheme == "gruvbox" then
		require("gruvbox").setup({
			-- No claro o Neovim precisa pintar o fundo, senão fica o do terminal (escuro)
			transparent_mode = theme.background == "dark",
			contrast = theme.contrast,
		})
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
