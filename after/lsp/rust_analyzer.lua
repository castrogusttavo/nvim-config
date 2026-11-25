---@type vim.lsp.Config
return {
	settings = {
		["rust-analyzer"] = {
			-- O próprio servidor observa os arquivos (o cliente não registra observadores)
			files = { watcher = "server" },
		},
	},
}
