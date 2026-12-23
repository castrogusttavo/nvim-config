-- Conversor de temas no formato do VS Code para o Neovim.
-- Lê ~/.config/nvim/themes/<nome>.json e mapeia:
--   * `colors`      -> grupos de interface (Normal, StatusLine, Pmenu, Diff...)
--   * `tokenColors` -> grupos de sintaxe (@keyword, @string, @function...)
-- Cores que o tema não define são derivadas do fundo e do texto (ou usam os padrões do VS Code).
-- Usado pelos temas monochrome e min (colors/*.lua). Para atualizar um tema, copie o JSON
-- de lumen-text/assets/themes/ para themes/.
local M = {}

--- Lê #rgb, #rgba, #rrggbb ou #rrggbbaa. Valores inválidos viram preto opaco (não derrubam o tema).
local function parse(hex)
	hex = tostring(hex):gsub("^#", "")
	if #hex == 3 or #hex == 4 then
		hex = hex:gsub(".", function(ch)
			return ch .. ch
		end)
	end
	local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
	if not (r and g and b) then
		return 0, 0, 0, 1
	end
	local a = #hex >= 8 and (tonumber(hex:sub(7, 8), 16) or 255) / 255 or 1
	return r, g, b, a
end

local function to_hex(r, g, b)
	return string.format("#%02x%02x%02x", r, g, b)
end

--- Mistura uma cor com transparência (#rrggbbaa) sobre um fundo opaco; sempre devolve #rrggbb
local function blend(fg, bg)
	local fr, fgc, fb, fa = parse(fg)
	local br, bgc, bb = parse(bg)
	local function mix(f, b)
		return math.floor(f * fa + b * (1 - fa) + 0.5)
	end
	return to_hex(mix(fr, br), mix(fgc, bgc), mix(fb, bb))
end

--- Cor intermediária entre a e b (t = 0 -> a, t = 1 -> b)
local function lerp(a, b, t)
	local ar, ag, ab = parse(a)
	local br, bg, bb = parse(b)
	local function m(x, y)
		return math.floor(x + (y - x) * t + 0.5)
	end
	return to_hex(m(ar, br), m(ag, bg), m(ab, bb))
end

-- Padrões do VS Code para o que o tema não define
local defaults = {
	dark = {
		error = "#f14c4c", warn = "#cca700", info = "#3794ff",
		added = "#81b88b", modified = "#e2c08d", deleted = "#c74e39",
		ansi = { "#000000", "#cd3131", "#0dbc79", "#e5e510", "#2472c8", "#bc3fbc", "#11a8cd", "#e5e5e5" },
		bright = { "#666666", "#f14c4c", "#23d18b", "#f5f43d", "#3b8eea", "#d670d6", "#29b8db", "#e5e5e5" },
	},
	light = {
		error = "#e51400", warn = "#bf8803", info = "#1a85ff",
		added = "#2ea043", modified = "#c69026", deleted = "#ad0707",
		ansi = { "#000000", "#cd3131", "#00bc00", "#949800", "#0451a5", "#bc05bc", "#0598bc", "#555555" },
		bright = { "#666666", "#cd3131", "#14ce14", "#b5ba00", "#0451a5", "#bc05bc", "#0598bc", "#a5a5a5" },
	},
}

---@param name string nome do arquivo em themes/ (sem .json), ex.: "min-dark"
---@param kind "dark"|"light"
function M.load(name, kind)
	local path = vim.fn.stdpath("config") .. "/themes/" .. name .. ".json"
	local ok, theme = pcall(function()
		return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
	end)
	if not ok then
		vim.notify("tema " .. name .. ": não consegui ler " .. path, vim.log.levels.ERROR)
		return
	end

	vim.cmd("highlight clear")
	if vim.fn.exists("syntax_on") == 1 then
		vim.cmd("syntax reset")
	end
	vim.o.termguicolors = true
	vim.g.colors_name = name

	local d = defaults[kind]
	local raw = theme.colors or {}
	local bg = blend(raw["editor.background"] or (kind == "dark" and "#1e1e1e" or "#ffffff"), "#000000")

	--- Cor da interface: usa a do tema (com transparência resolvida sobre o fundo) ou o padrão
	local function C(key, fallback)
		local v = raw[key]
		return v and blend(v, bg) or fallback
	end

	-- Regras de sintaxe, casadas por prefixo de escopo (como o TextMate): vence o escopo mais específico
	local rules = {}
	local default_fg
	for _, rule in ipairs(theme.tokenColors or {}) do
		local scopes = rule.scope
		if type(scopes) == "string" then
			scopes = vim.split(scopes, ",", { trimempty = true })
		end
		if not scopes or #scopes == 0 then
			default_fg = default_fg or (rule.settings or {}).foreground
		else
			for _, s in ipairs(scopes) do
				rules[#rules + 1] = { scope = vim.trim(s), settings = rule.settings or {} }
			end
		end
	end

	-- Texto do código: editor.foreground, senão a regra sem escopo (que o VS Code usa como padrão dos
	-- tokens). O "foreground" geral é a cor da interface, não a do código, e só entra como último recurso.
	local fg = blend(raw["editor.foreground"] or default_fg or raw["foreground"] or (kind == "dark" and "#d4d4d4" or "#333333"), bg)
	local token_default = default_fg and blend(default_fg, bg) or fg

	--- Procura a regra mais específica para um escopo. Devolve o estilo e o tamanho do casamento
	local function resolve(scope)
		local best, best_len
		for _, r in ipairs(rules) do
			local s = r.scope
			if scope == s or scope:sub(1, #s + 1) == s .. "." then
				if not best_len or #s >= best_len then
					best, best_len = r, #s
				end
			end
		end
		return best, best_len, best and best.scope
	end

	local function make_style(settings)
		local t = { fg = settings.foreground and blend(settings.foreground, bg) or token_default }
		for word in (settings.fontStyle or ""):gmatch("%S+") do
			t[word] = true
		end
		return t
	end

	--- Estilo de um escopo; sem regra, usa o texto padrão
	local function style(scope)
		local r = resolve(scope)
		return make_style(r and r.settings or {})
	end

	--- Primeiro escopo da lista com regra específica (contendo ".", ou seja, mais que o "variable" genérico);
	--- se nenhum, usa o último da lista como reserva
	local function pick(list)
		for i = 1, #list - 1 do
			local r, _, matched = resolve(list[i])
			if r and matched:find(".", 1, true) then
				return make_style(r.settings)
			end
		end
		return style(list[#list])
	end

	local function hl(group, val)
		vim.api.nvim_set_hl(0, group, val)
	end
	local function link(group, target)
		vim.api.nvim_set_hl(0, group, { link = target })
	end

	local text = style("variable")
	text.fg = text.fg or fg
	local comment = style("comment")
	local keyword = style("keyword")
	local punct = pick({ "keyword.operator", "punctuation", "keyword" })
	local string_ = pick({ "string.quoted", "string" })
	local constant = style("constant.numeric")
	local func = pick({ "entity.name.function", "support.function", "meta.function-call", "variable" })
	local type_ = pick({ "entity.name.type", "support.type", "entity.name.class", "variable" })
	local param = pick({ "variable.parameter.function", "variable.parameter", "variable" })
	local prop = pick({ "variable.other.property", "meta.object-literal.key", "variable" })
	local tag = pick({ "entity.name.tag", "entity.other.attribute-name", "keyword" })
	local heading = style("markup.heading")
	local italic = style("markup.italic")
	local url = style("markup.underline.link")
	local invalid = style("invalid")
	local builtin = pick({ "variable.language.this", "constant.language", "variable" })
	local regexp = pick({ "string.regexp", "string" })
	local bool = pick({ "constant.language", "constant.numeric" })

	-- Cores de interface (com reservas derivadas do fundo e do texto)
	local line_hl = C("editor.lineHighlightBackground", lerp(bg, fg, 0.06))
	local sel = C("editor.selectionBackground", lerp(bg, fg, 0.18))
	local find = C("editor.findMatchHighlightBackground", lerp(bg, fg, 0.14))
	local float_bg = C("editorSuggestWidget.background", C("dropdown.background", lerp(bg, fg, 0.05)))
	local float_border = C("editorSuggestWidget.border", C("dropdown.border", C("panel.border", lerp(bg, fg, 0.22))))
	local border = C("panel.border", C("sideBar.border", lerp(bg, fg, 0.18)))
	local line_nr = C("editorLineNumber.foreground", comment.fg)
	local line_nr_active = C("editorLineNumber.activeForeground", fg)
	local err = C("editorError.foreground", d.error)
	local warn = C("editorWarning.foreground", d.warn)
	local info = C("editorInfo.foreground", d.info)
	local bar_bg = C("statusBar.background", C("sideBar.background", lerp(bg, fg, 0.04)))
	local bar_fg = C("statusBar.foreground", C("sideBar.foreground", comment.fg))
	local list_sel_bg = C("list.activeSelectionBackground", lerp(bg, fg, 0.12))
	local list_sel_fg = C("list.activeSelectionForeground", fg)

	-- Interface do editor
	hl("Normal", { fg = fg, bg = bg })
	hl("NormalNC", { fg = fg, bg = bg })
	hl("NormalFloat", { fg = C("dropdown.foreground", fg), bg = float_bg })
	hl("FloatBorder", { fg = float_border, bg = float_bg })
	hl("FloatTitle", { fg = fg, bg = float_bg })
	hl("Cursor", { fg = bg, bg = C("editorCursor.foreground", fg) })
	link("lCursor", "Cursor")
	link("TermCursor", "Cursor")
	hl("CursorLine", { bg = line_hl })
	link("CursorColumn", "CursorLine")
	hl("ColorColumn", { bg = C("editorRuler.foreground", line_hl) })
	hl("LineNr", { fg = line_nr })
	hl("CursorLineNr", { fg = line_nr_active })
	hl("SignColumn", { bg = bg })
	hl("FoldColumn", { fg = line_nr, bg = bg })
	hl("Folded", { fg = comment.fg, bg = line_hl })
	hl("Visual", { bg = sel })
	link("VisualNOS", "Visual")
	hl("Search", { bg = find })
	-- O resultado atual da busca ganha contraste invertido, senão não se distingue dos demais
	hl("CurSearch", { fg = bg, bg = keyword.fg })
	link("IncSearch", "CurSearch")
	link("Substitute", "CurSearch")
	hl("MatchParen", { bg = C("editor.wordHighlightStrongBackground", sel), underline = true })
	hl("Whitespace", { fg = C("editorWhitespace.foreground", lerp(bg, fg, 0.15)) })
	link("NonText", "Whitespace")
	link("EndOfBuffer", "Whitespace")
	link("SpecialKey", "Whitespace")
	hl("Conceal", { fg = comment.fg })
	hl("Directory", { fg = keyword.fg })
	hl("Title", { fg = heading.fg })
	hl("ErrorMsg", { fg = err })
	hl("WarningMsg", { fg = warn })
	hl("MoreMsg", { fg = info })
	link("ModeMsg", "MoreMsg")
	link("Question", "MoreMsg")
	hl("WinSeparator", { fg = border, bg = bg })
	link("VertSplit", "WinSeparator")
	hl("StatusLine", { fg = bar_fg, bg = bar_bg })
	hl("StatusLineNC", { fg = C("activityBar.inactiveForeground", comment.fg), bg = bar_bg })
	hl("TabLine", { fg = C("tab.inactiveForeground", comment.fg), bg = C("tab.inactiveBackground", bar_bg) })
	hl("TabLineSel", { fg = C("tab.activeForeground", fg), bg = C("tab.activeBackground", bg) })
	hl("TabLineFill", { bg = C("editorGroupHeader.tabsBackground", bar_bg) })
	hl("Pmenu", { fg = C("dropdown.foreground", fg), bg = float_bg })
	hl("PmenuSel", { fg = list_sel_fg, bg = list_sel_bg })
	hl("PmenuSbar", { bg = C("scrollbarSlider.background", lerp(float_bg, fg, 0.1)) })
	hl("PmenuThumb", { bg = C("scrollbarSlider.hoverBackground", lerp(float_bg, fg, 0.25)) })
	link("WildMenu", "PmenuSel")
	link("QuickFixLine", "Visual")

	-- Diff e git
	local added = C("editorGutter.addedBackground", d.added)
	local modified = C("editorGutter.modifiedBackground", d.modified)
	local deleted = C("editorGutter.deletedBackground", d.deleted)
	hl("DiffAdd", { bg = C("diffEditor.insertedTextBackground", lerp(bg, added, 0.18)) })
	hl("DiffDelete", { fg = deleted, bg = C("diffEditor.removedTextBackground", lerp(bg, deleted, 0.18)) })
	hl("DiffChange", { bg = C("editor.wordHighlightBackground", lerp(bg, modified, 0.14)) })
	hl("DiffText", { bg = lerp(bg, modified, 0.3) })
	hl("Added", { fg = added })
	hl("Changed", { fg = modified })
	hl("Removed", { fg = deleted })
	for _, group in ipairs({ "GitSigns", "MiniDiffSign" }) do
		link(group .. "Add", "Added")
		link(group .. "Change", "Changed")
		link(group .. "Delete", "Removed")
	end

	-- Diagnósticos
	local function diag(level, color, underline)
		hl("Diagnostic" .. level, { fg = color })
		hl("DiagnosticVirtualText" .. level, { fg = color })
		hl("DiagnosticUnderline" .. level, { [underline] = true, sp = color })
	end
	diag("Error", err, "undercurl")
	diag("Warn", warn, "undercurl")
	diag("Info", info, "underdotted")
	diag("Hint", info, "underdotted")
	hl("DiagnosticOk", { fg = added })

	-- Sintaxe (grupos clássicos do Vim)
	hl("Comment", comment)
	hl("Constant", constant)
	hl("String", string_)
	link("Character", "String")
	link("Number", "Constant")
	hl("Boolean", bool)
	link("Float", "Constant")
	hl("Identifier", text)
	hl("Function", func)
	hl("Statement", keyword)
	for _, g in ipairs({ "Conditional", "Repeat", "Label", "Keyword", "Exception", "PreProc", "Include", "Define", "Macro", "PreCondit" }) do
		link(g, "Statement")
	end
	hl("Operator", punct)
	hl("Type", type_)
	for _, g in ipairs({ "StorageClass", "Structure", "Typedef" }) do
		link(g, "Type")
	end
	hl("Special", punct)
	for _, g in ipairs({ "SpecialChar", "Tag", "Delimiter", "SpecialComment", "Debug" }) do
		link(g, "Special")
	end
	hl("Underlined", { fg = url.fg, underline = true })
	hl("Error", { fg = invalid.fg })
	hl("Todo", { fg = keyword.fg, italic = true })

	-- Treesitter
	hl("@variable", text)
	hl("@variable.builtin", builtin)
	hl("@variable.parameter", param)
	hl("@variable.member", prop)
	hl("@property", prop)
	hl("@field", prop)
	hl("@constant", constant)
	hl("@constant.builtin", bool)
	hl("@number", constant)
	hl("@boolean", bool)
	hl("@string", string_)
	hl("@string.regexp", regexp)
	hl("@string.escape", constant)
	hl("@character", string_)
	hl("@function", func)
	hl("@function.call", func)
	hl("@function.builtin", func)
	hl("@function.method", func)
	hl("@function.method.call", func)
	hl("@constructor", type_)
	hl("@keyword", keyword)
	hl("@type", type_)
	hl("@type.builtin", type_)
	hl("@module", type_)
	hl("@attribute", tag)
	hl("@operator", punct)
	hl("@punctuation", punct)
	hl("@punctuation.bracket", punct)
	hl("@punctuation.delimiter", punct)
	hl("@tag", tag)
	hl("@tag.attribute", tag)
	hl("@tag.delimiter", punct)
	hl("@comment", comment)
	hl("@markup.heading", heading)
	hl("@markup.strong", style("markup.bold"))
	hl("@markup.italic", italic)
	hl("@markup.link", url)
	hl("@markup.link.url", url)
	hl("@markup.raw", string_)

	-- Plugins
	hl("SnacksIndent", { fg = C("editorIndentGuide.background", lerp(bg, fg, 0.12)) })
	hl("SnacksIndentScope", { fg = C("editorIndentGuide.activeBackground", lerp(bg, fg, 0.4)) })
	hl("WhichKeyNormal", { bg = float_bg })

	-- Cores do terminal embutido
	local names = { "Black", "Red", "Green", "Yellow", "Blue", "Magenta", "Cyan", "White" }
	for i, n in ipairs(names) do
		vim.g["terminal_color_" .. (i - 1)] = C("terminal.ansi" .. n, d.ansi[i])
		vim.g["terminal_color_" .. (i + 7)] = C("terminal.ansiBright" .. n, d.bright[i])
	end
end

return M
