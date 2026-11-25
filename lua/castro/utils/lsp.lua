local M = {}

-- Sem observadores de arquivo no cliente: o Neovim não permite excluir pastas como
-- node_modules, .next, target ou .venv deles, e varrê-las bloqueia a thread principal
-- por segundos. Aplicado por servidor porque alguns (tailwind) trazem capabilities
-- próprias que ignoram o "*". Os servidores têm observadores próprios com exclusões.
local no_watch = {
	workspace = {
		didChangeWatchedFiles = { dynamicRegistration = false },
	},
}

--- Habilita (ou desabilita) servidores LSP aplicando a regra acima.
--- Use SEMPRE esta função no lugar de vim.lsp.enable, inclusive para linguagens novas.
---@param names string|string[]
---@param enable? boolean
function M.enable(names, enable)
	names = type(names) == "table" and names or { names }
	for _, name in ipairs(names) do
		vim.lsp.config(name, { capabilities = no_watch })
	end
	vim.lsp.enable(names, enable ~= false)
end

return M
