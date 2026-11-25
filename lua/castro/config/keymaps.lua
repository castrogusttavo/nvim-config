local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Apagar sem copiar para o registro
map("n", "x", '"_x', opts)
map("n", "<leader>d", '"_d', opts)
map("v", "<leader>d", '"_d', opts)
map("n", "<leader>c", '"_c', opts)
map("v", "<leader>c", '"_c', opts)
map("v", "<leader>p", '"_dP', opts)
-- Apagar palavra para trás sem copiar
map("n", "dw", 'vb"_d', opts)

-- Incrementar / decrementar números
map("n", "+", "<C-a>", opts)
map("n", "-", "<C-x>", opts)

-- Avançar na jump list (Ctrl+o volta). O Ctrl+i nativo é o mesmo que Tab no terminal,
-- e o Ctrl+m é o mesmo que Enter; por isso usamos Alt+o.
map("n", "<M-o>", "<C-i>", { desc = "Avançar na jump list" })

-- Selecionar tudo
map("n", "<C-a>", "gg<S-v>G", opts)

-- Abas
map("n", "te", ":tabedit<Return>", opts)
map("n", "tc", ":tabclose<Return>", opts)
map("n", "<Tab>", ":tabnext<Return>", opts)
map("n", "<S-Tab>", ":tabprev<Return>", opts)

-- Dividir janela
map("n", "ss", ":split<Return>", opts)
map("n", "sv", ":vsplit<Return>", opts)

-- Mover entre janelas
map("n", "sh", "<C-w>h", opts)
map("n", "sj", "<C-w>j", opts)
map("n", "sk", "<C-w>k", opts)
map("n", "sl", "<C-w>l", opts)

-- Nova linha sem continuar comentário
map("n", "<leader>o", "o<Esc>^Da", opts)
map("n", "<leader>O", "O<Esc>^Da", opts)

-- Fechar buffers ocultos (exceto os com alterações não salvas)
map("n", "<leader>bd", function()
	require("castro.utils.editor").delete_hidden_buffers()
end, { desc = "Fechar buffers ocultos" })

-- Copiar caminho do arquivo com a linha (para colar em agentes de IA, issues etc.)
map("n", "<leader>yf", function()
	require("castro.utils.editor").yank_relative_path_with_line()
end, { desc = "Copiar caminho relativo com a linha" })
map("n", "<leader>yp", function()
	require("castro.utils.editor").yank_absolute_path_with_line()
end, { desc = "Copiar caminho absoluto com a linha" })
map("v", "<leader>cc", ":<C-u>lua require('castro.utils.editor').copy_as_codeblock()<CR>", {
	desc = "Copiar seleção como bloco de código",
})

-- package.json do projeto numa janela flutuante
map("n", "<leader>j", function()
	require("castro.utils.editor").open_package_json()
end, { desc = "Abrir package.json" })

-- Reiniciar o Neovim (restaura janelas, abas e buffers)
map("n", "ZR", "<cmd>restart<cr>", { desc = "Reiniciar o Neovim" })
