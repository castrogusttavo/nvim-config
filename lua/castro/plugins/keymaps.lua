local keymap = vim.keymap

local map = function(keymaps)
	for _, entry in ipairs(keymaps) do
		keymap.set(entry.mode or "n", entry[1], entry[2], {
			desc = entry.desc,
			silent = entry.silent ~= false,
			noremap = entry.noremap ~= false,
			expr = entry.expr,
			nowait = entry.nowait,
			buffer = entry.buffer,
		})
	end
end

-- Oil: explorador de arquivos
map({
	{
		"sf",
		function()
			require("oil").open_float(nil, { preview = {} })
		end,
		desc = "Explorador de arquivos",
	},
})

-- LSP
local Snacks = require("snacks")
map({
	{
		"gI",
		function()
			-- Com o vtsls, vai à definição real (pula os .d.ts); senão, à implementação
			local clients = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })
			if #clients > 0 then
				local params = vim.lsp.util.make_position_params(0, "utf-16")
				clients[1]:request("workspace/executeCommand", {
					command = "typescript.goToSourceDefinition",
					arguments = { params.textDocument.uri, params.position },
				}, function(err, result)
					if err then
						vim.notify("goToSourceDefinition: " .. err.message, vim.log.levels.ERROR)
						return
					end
					if result and #result > 0 then
						vim.lsp.util.show_document(result[1], "utf-16", { focus = true })
					else
						vim.notify("Nenhuma definição de código-fonte encontrada", vim.log.levels.INFO)
					end
				end, 0)
			else
				vim.lsp.buf.implementation()
			end
		end,
		desc = "Ir para a definição real / implementação",
	},
	{
		"gd",
		function()
			Snacks.picker.lsp_definitions({ jump = { reuse_win = false } })
		end,
		desc = "Ir para a definição",
	},
	{ "gD", Snacks.picker.lsp_declarations, desc = "Ir para a declaração" },
	{ "gy", Snacks.picker.lsp_type_definitions, desc = "Ir para a definição do tipo" },
	{ "gr", Snacks.picker.lsp_references, desc = "Referências", nowait = true },
	{ "K", vim.lsp.buf.hover, desc = "Documentação" },
	{ "gK", vim.lsp.buf.signature_help, desc = "Ajuda de assinatura" },
	{ "<c-k>", vim.lsp.buf.signature_help, desc = "Ajuda de assinatura", mode = "i" },
	{
		"<c-j>",
		function()
			vim.diagnostic.jump({ count = 1, float = true })
		end,
		desc = "Próximo diagnóstico",
	},
	{ "<leader>ca", vim.lsp.buf.code_action, desc = "Code actions", mode = { "n", "x" } },
	{ "<leader>cr", vim.lsp.buf.rename, desc = "Renomear símbolo" },
	{
		"<leader>f",
		function()
			require("conform").format()
		end,
		desc = "Formatar",
		mode = { "n", "x" },
	},
})

-- Snacks: pickers e utilidades
map({
	{ "<leader>cl", Snacks.picker.lsp_config, desc = "Info do LSP" },
	{ "<leader>cR", Snacks.rename.rename_file, desc = "Renomear arquivo" },
	{ ";f", Snacks.picker.files, desc = "Buscar arquivos" },
	{ ";r", Snacks.picker.grep, desc = "Buscar texto" },
	{ ";;", Snacks.picker.resume, desc = "Reabrir último picker" },
	{
		"\\\\",
		function()
			Snacks.picker.buffers({
				confirm = function(picker, item)
					picker:close()
					if not item then
						return
					end
					-- Se o buffer já está numa janela (em qualquer aba), vai para ela
					vim.schedule(function()
						for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
							for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
								if vim.api.nvim_win_get_buf(win) == item.buf then
									vim.api.nvim_set_current_tabpage(tab)
									vim.api.nvim_set_current_win(win)
									return
								end
							end
						end
						vim.api.nvim_set_current_buf(item.buf)
					end)
				end,
			})
		end,
		desc = "Listar buffers",
	},
	{ ";e", Snacks.picker.diagnostics, desc = "Diagnósticos" },
	{ ";c", Snacks.picker.lsp_incoming_calls, desc = "Chamadas de entrada (LSP)" },
	{ ";n", Snacks.picker.notifications, desc = "Notificações" },
	{ ";k", Snacks.picker.keymaps, desc = "Buscar atalhos (keymaps)" },
	{
		";g",
		function()
			require("castro.utils.lazygit").open()
		end,
		desc = "Lazygit",
	},
	{ ";h", Snacks.picker.git_diff, desc = "Hunks do git" },
	{
		"]]",
		function()
			Snacks.words.jump(vim.v.count1)
		end,
		desc = "Próxima ocorrência",
		mode = { "n", "t" },
	},
	{
		"[[",
		function()
			Snacks.words.jump(-vim.v.count1)
		end,
		desc = "Ocorrência anterior",
		mode = { "n", "t" },
	},
})

-- Gitsigns
map({
	{
		"<leader>gb",
		function()
			require("gitsigns").blame_line()
		end,
		desc = "Blame da linha",
	},
	{
		"<leader>gB",
		function()
			require("gitsigns").blame()
		end,
		desc = "Blame do buffer",
	},
	{
		"<leader>go",
		function()
			-- Abre o arquivo como estava no commit que alterou a linha, numa aba nova
			local async = require("gitsigns.async")
			local cache = require("gitsigns.cache").cache

			async.run(function()
				local bufnr = vim.api.nvim_get_current_buf()
				local lnum = vim.api.nvim_win_get_cursor(0)[1]
				local bcache = cache[bufnr]
				if not bcache then
					return
				end

				bcache:get_blame(lnum)
				local blame = bcache.blame
				if not blame or not blame.entries or not blame.entries[lnum] then
					return
				end

				local info = blame.entries[lnum]
				local sha = info.commit.sha

				-- sha zerado = linha ainda não commitada
				if tonumber("0x" .. sha:sub(1, 8)) == 0 then
					vim.notify("Linha ainda não commitada", vim.log.levels.WARN)
					return
				end

				vim.cmd.tabnew()
				require("gitsigns.actions.diffthis").show(bufnr, sha, info.filename)
				async.schedule()
				pcall(vim.api.nvim_win_set_cursor, 0, { info.orig_lnum or lnum, 0 })
			end)
		end,
		desc = "Abrir arquivo do commit do blame",
	},
	{
		"<leader>gs",
		function()
			local gs = require("gitsigns")
			if #(gs.get_hunks() or {}) > 0 then
				gs.stage_buffer()
			else
				gs.reset_buffer_index()
			end
		end,
		desc = "Stage / unstage do buffer",
	},
	{
		"<leader>gh",
		function()
			require("gitsigns").stage_hunk()
		end,
		desc = "Stage / unstage do hunk",
	},
})

-- mini.diff
map({
	{
		"<leader>gd",
		function()
			require("mini.diff").toggle_overlay()
		end,
		desc = "Liga/desliga o overlay do diff",
	},
})

-- Claude Code (o Claude roda num terminal separado e se conecta ao Neovim)
map({
	{ "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude: adicionar o buffer atual" },
	{ "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Claude: enviar a seleção" },
	{ "<leader>ai", "<cmd>ClaudeCodeStatus<cr>", desc = "Claude: status da conexão" },
	{ "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: aceitar o diff" },
	{ "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: recusar o diff" },
})
-- No oil, <leader>as adiciona o arquivo sob o cursor ao contexto do Claude
vim.api.nvim_create_autocmd("FileType", {
	pattern = "oil",
	callback = function(ev)
		keymap.set("n", "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", {
			buffer = ev.buf,
			silent = true,
			desc = "Claude: adicionar arquivo",
		})
	end,
})

-- codediff
map({
	{ "<leader>dv", "<cmd>CodeDiff<cr>", desc = "Liga/desliga o CodeDiff" },
	{ "<leader>dh", "<cmd>CodeDiff history %<cr>", desc = "Histórico do arquivo" },
	{ "<leader>dH", "<cmd>CodeDiff history<cr>", desc = "Histórico do repositório" },
})
