local M = {}

--- Janela de onde o lazygit foi aberto. Os arquivos abertos de dentro dele (`e`)
--- são editados nela, em vez de irem para uma aba nova ou para a primeira janela.
local origin_win = nil

--- Abre o lazygit lembrando a janela atual como destino dos arquivos.
function M.open()
	origin_win = vim.api.nvim_get_current_win()
	Snacks.lazygit()
end

--- Foca a janela de origem para o `nvim --remote <arquivo>` seguinte editar nela.
--- Se a janela não existir mais, o `--remote` cai na janela atual.
function M.focus_origin()
	if origin_win and vim.api.nvim_win_is_valid(origin_win) then
		pcall(vim.api.nvim_set_current_win, origin_win)
	end
end

-- Fala com a instância do Neovim que abriu o lazygit ($NVIM é o socket RPC dela).
local nvim_server = 'nvim --server "$NVIM"'

local focus_launch_pane = nvim_server .. [[ --remote-send '<Cmd>lua require("castro.utils.lazygit").focus_origin()<CR>']]

--- Monta o comando `os.edit` / `os.editAtLine` do lazygit (sintaxe sh/zsh/bash).
--- O lazygit preenche `{{filename}}` (já com aspas) e `{{line}}`.
---@param opts? { at_line?: boolean } também vai para `{{line}}` depois de abrir
---@return string
function M.edit_command(opts)
	local at_line = opts and opts.at_line

	-- Sem $NVIM o lazygit foi aberto fora do Neovim: edita direto.
	local outside_neovim = at_line and "nvim +{{line}} -- {{filename}}" or "nvim -- {{filename}}"

	-- Dentro do Neovim: fecha o lazygit, volta à janela de origem e abre o arquivo lá.
	local inside_neovim = {
		nvim_server .. ' --remote-send "q"',
		focus_launch_pane,
		nvim_server .. " --remote {{filename}}",
	}
	if at_line then
		inside_neovim[#inside_neovim + 1] = nvim_server .. ' --remote-send ":{{line}}<CR>"'
	end

	return ('if [ -z "$NVIM" ]; then %s; else %s; fi'):format(outside_neovim, table.concat(inside_neovim, "; "))
end

return M
