require("mason").setup()
require("mason-tool-installer").setup({
	ensure_installed = {
		"lua-language-server",
		"stylua",
		"biome",
		"prettier",
		"prettierd",
		"shfmt",
		"eslint-lsp",
		"oxlint",
		"oxfmt",
		"tailwindcss-language-server",
		"css-lsp",
		"vtsls",
		"tsgo",
		"rust-analyzer",
		-- Python
		"basedpyright",
		"ruff",
		-- Go
		"gopls",
		"gofumpt",
		"goimports",
		-- PHP
		"intelephense",
		-- Bash, JSON, YAML, HTML, TOML
		"bash-language-server",
		"json-lsp",
		"yaml-language-server",
		"html-lsp",
		"taplo",
	},
	auto_update = false,
	run_on_start = true,
})

local capabilities = {
	workspace = {
		fileOperations = {
			didRename = true,
			willRename = true,
		},
	},
}
vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities(capabilities),
})

-- Para linguagens novas, habilite o servidor por aqui (não use vim.lsp.enable direto)
local lsp = require("castro.utils.lsp")

lsp.enable({
	"eslint",
	"oxlint",
	"lua_ls",
	"cssls",
	"tailwindcss",
	"rust_analyzer",
	"basedpyright",
	"ruff",
	"gopls",
	"intelephense",
	"bashls",
	"jsonls",
	"yamlls",
	"html",
	"taplo",
})

-- Servidor de TypeScript: vtsls (tsserver clássico) ou tsgo (TypeScript 7 nativo).
-- Só um fica ativo por vez; a escolha é lembrada entre sessões.
local ts_servers = { vtsls = "vtsls", tsgo = "tsc" } -- nome exibido -> config do lspconfig
local ts_state_file = vim.fn.stdpath("data") .. "/ts_server"

local function ts_current()
	local ok, lines = pcall(vim.fn.readfile, ts_state_file)
	local name = ok and lines[1] or "vtsls"
	return ts_servers[name] and name or "vtsls"
end

local function ts_use(name)
	for display, config in pairs(ts_servers) do
		lsp.enable(config, display == name)
	end
	pcall(vim.fn.writefile, { name }, ts_state_file)
end

ts_use(ts_current())

vim.api.nvim_create_user_command("TsServer", function(opts)
	local name = opts.args
	if name == "" then
		vim.notify("Servidor TypeScript ativo: " .. ts_current(), vim.log.levels.INFO)
		return
	end
	if not ts_servers[name] then
		vim.notify("Servidor inválido: " .. name .. " (use vtsls ou tsgo)", vim.log.levels.ERROR)
		return
	end
	ts_use(name)
	vim.notify("Servidor TypeScript: " .. name, vim.log.levels.INFO)
end, {
	nargs = "?",
	complete = function()
		return vim.tbl_keys(ts_servers)
	end,
	desc = "Alterna o servidor de TypeScript (vtsls ou tsgo)",
})

local icons = require("castro.utils.icons")
vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	virtual_text = {
		spacing = 4,
		source = "if_many",
		prefix = "●",
		format = function(d)
			if d.code then
				return string.format("%s (%s: %s)", d.message, d.source or "?", d.code)
			end
			return d.message
		end,
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
			[vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
			[vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
			[vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
		},
	},
})
