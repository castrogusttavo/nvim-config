-- Destaca TODO, FIXME, NOTE etc. nos comentários
require("todo-comments").setup()

-- Completion
require("blink.cmp").setup({
	snippets = { preset = "default" },
	completion = {
		accept = { auto_brackets = { enabled = true } },
		menu = {
			border = "none",
			draw = { treesitter = { "lsp" } },
		},
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 200,
		},
	},
	cmdline = {
		enabled = true,
		keymap = {
			preset = "cmdline",
			["<Right>"] = false,
			["<Left>"] = false,
		},
		completion = {
			list = { selection = { preselect = false } },
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			ghost_text = { enabled = true },
		},
	},
	-- Enter aceita a sugestão
	keymap = {
		preset = "enter",
		["<C-y>"] = { "select_and_accept" },
	},
	appearance = {
		kind_icons = require("castro.utils.icons").kinds,
	},
})

-- Git: marcas na margem, blame e hunks
require("gitsigns").setup()
-- :GitLink copia a URL do GitHub da linha atual
require("gitlinker").setup()

-- Diff inline (hunks inteiros, como no `git diff`)
require("mini.diff").setup({
	view = { overlay_style = "hunk" },
	mappings = {
		goto_next = "]c",
		goto_prev = "[c",
	},
})

-- Diff lado a lado e histórico de arquivos
require("codediff").setup({
	explorer = {
		width = 50,
		auto_open_on_cursor = true,
		view_mode = "tree", -- "list" ou "tree"
		line_stats = { enabled = true },
	},
	diff = {
		compact = true,
		compact_context_lines = 8,
		compact_sync_folds = true,
	},
	keymaps = {
		view = {},
	},
})

-- Mostra cores (hex, rgb, hsl, ANSI, variáveis CSS) no próprio código
vim.lsp.document_color.enable(false)
require("nvim-highlight-colors").setup({
	render = "background",
	enable_hex = true,
	enable_short_hex = true,
	enable_rgb = true,
	enable_hsl = true,
	enable_hsl_without_function = true,
	enable_ansi = true,
	enable_var_usage = true,
	enable_tailwind = false,
})

-- Fecha automaticamente (), [], {}, aspas
require("mini.pairs").setup({
	modes = { insert = true, command = true, terminal = false },
})

-- Formatação
-- O primeiro formatador disponível vence. O biome e o oxfmt só valem em projetos que
-- têm a config deles (biome.json / .oxfmtrc.json); senão cai para o prettier.
local oxfmt = { "biome", "oxfmt", "prettierd", "prettier", stop_after_first = true }
require("conform").setup({
	default_format_opts = {
		timeout_ms = 3000,
		async = false,
		quiet = false,
		lsp_format = "fallback",
	},
	formatters_by_ft = {
		javascript = oxfmt,
		typescript = oxfmt,
		javascriptreact = oxfmt,
		typescriptreact = oxfmt,
		json = oxfmt,
		css = oxfmt,
		html = oxfmt,
		markdown = oxfmt,
		yaml = oxfmt,
		less = oxfmt,
		scss = oxfmt,
		["markdown.mdx"] = oxfmt,
		lua = { "stylua" },
		python = { "ruff_organize_imports", "ruff_format" },
		go = { "goimports", "gofumpt" },
		sh = { "shfmt" },
		fish = { "fish_indent" },
	},
	formatters = {
		-- Só usa o oxfmt se o projeto tiver .oxfmtrc.json; senão cai para o prettier
		oxfmt = { require_cwd = true },
	},
	format_on_save = function(bufnr)
		if vim.b[bufnr].disable_autoformat then
			return
		end
		return { timeout_ms = 500, lsp_fallback = true }
	end,
})
