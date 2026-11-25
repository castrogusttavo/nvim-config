-- Pastas de dependências, build e cache que nenhuma ferramenta deve varrer.
-- Fonte única: options (wildignore), LSP e, mais adiante, os pickers usam esta lista.
local M = {}

M.dirs = {
	-- Controle de versão
	".git",
	-- JS/TS
	"node_modules",
	".next",
	".nuxt",
	".svelte-kit",
	".turbo",
	".vercel",
	"dist",
	"build",
	"out",
	"coverage",
	-- Python
	".venv",
	"venv",
	"__pycache__",
	".mypy_cache",
	".pytest_cache",
	".ruff_cache",
	".tox",
	-- Rust / Java / Kotlin
	"target",
	".gradle",
	-- Go / PHP
	"vendor",
	-- Outros
	".idea",
	".cache",
}

--- Globs no formato `**/pasta/**` (LSP, tailwind)
---@return string[]
function M.globs()
	return vim.tbl_map(function(d)
		return "**/" .. d .. "/**"
	end, M.dirs)
end

--- Padrões no formato `*/pasta/*` (wildignore)
---@return string[]
function M.wildignore()
	return vim.tbl_map(function(d)
		return "*/" .. d .. "/*"
	end, M.dirs)
end

return M
