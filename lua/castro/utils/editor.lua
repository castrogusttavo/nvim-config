local M = {}

-- Marcadores para detectar a raiz do projeto
local root_patterns = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

local function get_cwd()
	return vim.uv.cwd() or vim.fn.getcwd()
end

local function normalize(path)
	if path:sub(1, 1) == "~" then
		path = vim.fn.expand(path)
	end
	path = vim.uv.fs_realpath(path) or path
	return (path:gsub("/$", ""))
end

local function get_root()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" then
		path = get_cwd()
	end
	path = vim.fs.dirname(path)

	local root = vim.fs.find(root_patterns, { path = path, upward = true })[1]
	if root then
		return normalize(vim.fs.dirname(root))
	end
	return normalize(get_cwd())
end

local function file_exists(filepath)
	local stat = vim.uv.fs_stat(filepath)
	return stat ~= nil and stat.type == "file"
end

--- Abre o package.json do projeto numa janela flutuante de 80%
function M.open_package_json()
	local root = get_root()
	local package_json = root .. "/package.json"

	if not file_exists(package_json) then
		vim.notify("package.json não encontrado na raiz do projeto: " .. root, vim.log.levels.WARN)
		return
	end

	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)
	local col = math.floor((vim.o.columns - width) / 2)
	local row = math.floor((vim.o.lines - height) / 2)

	local buf = vim.fn.bufadd(package_json)
	vim.fn.bufload(buf)

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = col,
		row = row,
		style = "minimal",
		border = "rounded",
		title = " package.json ",
		title_pos = "center",
	})
	vim.wo[win].winblend = 0
	vim.wo[win].cursorline = true

	local function close()
		vim.api.nvim_win_close(win, true)
	end
	vim.keymap.set("n", "q", close, { buffer = buf, silent = true })
	vim.keymap.set("n", "<Esc>", close, { buffer = buf, silent = true })
end

--- Copia as linhas selecionadas como bloco de código Markdown com arquivo e linha
function M.copy_as_codeblock()
	local start_line = vim.fn.line("'<")
	local end_line = vim.fn.line("'>")
	local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

	local filepath = vim.api.nvim_buf_get_name(0)
	if filepath == "" then
		vim.notify("O buffer não tem nome de arquivo", vim.log.levels.WARN)
		return
	end

	local relative = filepath:sub(#get_root() + 2)
	local ft_to_lang = {
		typescriptreact = "tsx",
		javascriptreact = "jsx",
		typescript = "ts",
		javascript = "js",
	}
	local lang = ft_to_lang[vim.bo.filetype] or vim.bo.filetype

	local result = { "```" .. lang .. ' filename="' .. relative .. '" line=' .. start_line }
	vim.list_extend(result, lines)
	table.insert(result, "```")

	vim.fn.setreg("+", table.concat(result, "\n"))
	vim.notify("Copiadas " .. #lines .. " linhas como bloco de código", vim.log.levels.INFO)
end

--- Fecha os buffers que não aparecem em nenhuma janela (pula os não salvos)
function M.delete_hidden_buffers()
	local visible = {}
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		visible[vim.api.nvim_win_get_buf(win)] = true
	end

	local deleted, skipped = 0, 0
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.bo[buf].buflisted and not visible[buf] then
			if vim.bo[buf].modified then
				skipped = skipped + 1
			else
				vim.api.nvim_buf_delete(buf, {})
				deleted = deleted + 1
			end
		end
	end

	local msg = "Fechados " .. deleted .. " buffer(s) oculto(s)"
	if skipped > 0 then
		msg = msg .. " (" .. skipped .. " ignorado(s), com alterações não salvas)"
	end
	vim.notify(msg, vim.log.levels.INFO)
end

--- Liga ou desliga o formatador (ao salvar) no buffer atual
function M.toggle_formatter()
	local bufnr = vim.api.nvim_get_current_buf()
	if vim.b[bufnr].disable_autoformat then
		vim.b[bufnr].disable_autoformat = false
		vim.notify("Formatador ativado neste buffer", vim.log.levels.INFO)
	else
		vim.b[bufnr].disable_autoformat = true
		vim.notify("Formatador desativado neste buffer", vim.log.levels.WARN)
	end
end

function M.yank_relative_path_with_line()
	local path = vim.fn.expand("%:.") .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	vim.notify("Copiado: " .. path, vim.log.levels.INFO)
end

function M.yank_absolute_path_with_line()
	local path = vim.fn.expand("%:p") .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	vim.notify("Copiado: " .. path, vim.log.levels.INFO)
end

return M
