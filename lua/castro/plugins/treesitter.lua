local TS = require("nvim-treesitter")

local ensure_installed = {
	"astro", "bash", "c", "cmake", "cpp", "css", "diff", "fish", "gitignore", "go",
	"graphql", "html", "http", "java", "javascript", "jsdoc", "json", "lua", "luadoc",
	"luap", "markdown", "markdown_inline", "php", "printf", "python", "query", "regex",
	"rust", "scss", "sql", "svelte", "toml", "tsx", "typescript", "vim", "vimdoc", "xml",
	"yaml",
}

-- Precisa do CLI tree-sitter e de um compilador C
if vim.fn.executable("tree-sitter") == 1 then
	TS.install(ensure_installed)
end

-- Instala automaticamente o parser de linguagens novas ao abrir o arquivo
require("treesitter-autoinstall").setup()

-- MDX não tem parser próprio; usa o do Markdown
vim.filetype.add({ extension = { mdx = "mdx" } })
vim.treesitter.language.register("markdown", "mdx")

-- Indentação via Treesitter
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
	callback = function(ev)
		local lang = vim.treesitter.language.get_lang(ev.match)
		if not lang or not vim.treesitter.language.add(lang) then
			return
		end
		vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end,
})
