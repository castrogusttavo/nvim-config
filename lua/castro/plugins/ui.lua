require("solarized-osaka").setup({
	style = "vivid",
	transparent = true,
})

-- Carrega o último tema escolhido (padrão: solarized-osaka)
require("castro.utils.theme").load()

local icons = require("castro.utils.icons")
local ignore = require("castro.utils.ignore")
local lualine_utils = require("castro.utils.lualine")

-- Ícones (também simula o nvim-web-devicons para outros plugins)
require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

-- Statusline
require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = true,
		refresh = {
			events = {
				"WinEnter",
				"BufEnter",
				"BufWritePost",
				"SessionLoadPost",
				"FileChangedShellPost",
				"VimResized",
				"Filetype",
				"CursorMoved",
				"CursorMovedI",
				"ModeChanged",
				"RecordingEnter",
				"RecordingLeave",
			},
		},
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = {
			-- Nome do projeto (só aparece quando a raiz difere da pasta atual)
			lualine_utils.root_dir(),
			{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
			{
				lualine_utils.pretty_path({
					length = 0,
					relative = "cwd",
					modified_hl = "MatchParen",
					directory_hl = "",
					filename_hl = "Bold",
					modified_sign = "",
					readonly_icon = " 󰌾 ",
				}),
			},
		},
		lualine_x = {
			lualine_utils.macro_recording(),
			{
				"diagnostics",
				symbols = {
					error = icons.diagnostics.Error,
					warn = icons.diagnostics.Warn,
					info = icons.diagnostics.Info,
					hint = icons.diagnostics.Hint,
				},
			},
			{
				"diff",
				symbols = {
					added = icons.git.added,
					modified = icons.git.modified,
					removed = icons.git.removed,
				},
				-- Usa os dados do gitsigns quando disponíveis
				source = function()
					local gs = vim.b.gitsigns_status_dict
					if gs then
						return { added = gs.added, modified = gs.changed, removed = gs.removed }
					end
				end,
			},
		},
		lualine_y = { { "progress", separator = " ", padding = { left = 1, right = 1 } } },
		lualine_z = { { "location", padding = { left = 1, right = 1 } } },
	},
})

-- Nome do arquivo no canto de cada janela
require("incline").setup({
	window = {
		margin = { vertical = 0, horizontal = 1 },
		zindex = 10,
	},
	hide = {
		cursorline = "smart",
	},
	render = function(props)
		local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
		if vim.bo[props.buf].modified then
			filename = "[+] " .. filename
		end
		local icon, hl = MiniIcons.get("file", filename)
		return { { icon, group = hl }, { " " }, { filename } }
	end,
})

-- Tabline própria (aparece a partir de 2 abas). Recria as cores a cada troca de tema.
local tabline = require("castro.utils.tabline")
local function setup_tabline()
	pcall(tabline.setup)
end
setup_tabline()
vim.api.nvim_create_autocmd("ColorScheme", { callback = setup_tabline })
vim.o.showtabline = 1
vim.o.tabline = "%!v:lua.require('castro.utils.tabline').render()"

-- Snacks: picker, notificações, guias de indentação, coluna de status, palavras e lazygit
local lazygit_utils = require("castro.utils.lazygit")
require("snacks").setup({
	indent = { enabled = true },
	scroll = { enabled = false },
	picker = {
		enabled = true,
		sources = {
			files = { hidden = true, exclude = ignore.dirs },
			grep = { hidden = true, exclude = ignore.dirs },
		},
		layouts = {
			default = { layout = { width = 0.9, height = 0.9 } },
		},
	},
	notifier = { enabled = true },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	lazygit = {
		enabled = true,
		configure = true, -- aplica o preset nvim-remote e sincroniza o tema
		config = {
			-- Abre os arquivos escolhidos no lazygit na janela de onde ele foi aberto
			os = {
				edit = lazygit_utils.edit_command(),
				editAtLine = lazygit_utils.edit_command({ at_line = true }),
			},
		},
		theme = {
			activeBorderColor = { fg = "WarningMsg", bold = true },
		},
	},
})

-- Linha de comando (:) numa caixa flutuante
require("tiny-cmdline").setup({
	position = { y = "20%" },
})

vim.api.nvim_create_user_command("Theme", function()
	require("castro.utils.theme").select()
end, { desc = "Escolher tema" })

vim.keymap.set("n", "<leader>ut", "<cmd>Theme<cr>", { desc = "Escolher tema" })
