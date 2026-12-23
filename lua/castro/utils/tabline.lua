local M = {}

-- Constants
local SOLID_LEFT_ARROW = "" -- nf-ple-lower_right_triangle (U+e0ba)
local SOLID_RIGHT_ARROW = "" -- nf-ple-lower_left_triangle (U+e0b8)
local MAX_NAME_LENGTH = 20
local TRUNCATE_TO = 17

---Cor (fg/bg) de um grupo de realce já resolvido
local function hl_color(name, attr)
	local h = vim.api.nvim_get_hl(0, { name = name, link = false })
	return h[attr]
end

---Setup highlight groups for the tabline.
---No solarized-osaka usa a paleta dele; nos outros temas deriva as cores dos grupos do tema.
function M.setup()
	local active_fg, active_bg, inactive_fg, inactive_bg, fill_bg

	local ok, colors_mod = pcall(require, "solarized-osaka.colors")
	if vim.g.colors_name == "solarized-osaka" and ok then
		local colors = colors_mod.setup()
		active_fg, active_bg = colors.base4, colors.yellow
		inactive_fg, inactive_bg = colors.base0, colors.base02
		fill_bg = "NONE" -- o fundo do solarized é transparente
	else
		local normal_fg, normal_bg = hl_color("Normal", "fg"), hl_color("Normal", "bg")
		active_bg = hl_color("Keyword", "fg") or normal_fg
		active_fg = normal_bg or hl_color("Normal", "bg")
		inactive_fg = hl_color("Comment", "fg") or normal_fg
		inactive_bg = hl_color("CursorLine", "bg") or hl_color("StatusLine", "bg")
		fill_bg = normal_bg or "NONE"
	end

	vim.api.nvim_set_hl(0, "TabLineActive", { fg = active_fg, bg = active_bg, bold = true })
	vim.api.nvim_set_hl(0, "TabLineInactive", { fg = inactive_fg, bg = inactive_bg })
	-- Os separadores (setas) pintam com a cor da aba sobre o fundo da área vazia
	vim.api.nvim_set_hl(0, "TabLineSepActive", { fg = active_bg, bg = fill_bg })
	vim.api.nvim_set_hl(0, "TabLineSepInactive", { fg = inactive_bg, bg = fill_bg })
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = fill_bg })
end

---Get file icon using MiniIcons with fallback
---@param filename string
---@return string icon, string hl
local function get_icon(filename)
	if MiniIcons and MiniIcons.get then
		return MiniIcons.get("file", filename)
	end
	return "", "Normal"
end

---Get display name for a buffer
---@param bufnr number
---@return string name, string icon
local function get_buf_info(bufnr)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local buftype = vim.bo[bufnr].buftype
	local filetype = vim.bo[bufnr].filetype

	-- Handle special buffer types
	if buftype == "terminal" then
		return "[Terminal]", ""
	end

	if filetype == "oil" then
		local dir = bufname:gsub("^oil://", "")
		dir = vim.fn.fnamemodify(dir, ":~")
		if #dir > MAX_NAME_LENGTH then
			dir = "…" .. dir:sub(-TRUNCATE_TO)
		end
		return dir, ""
	end

	if bufname == "" then
		return "[No Name]", ""
	end

	local filename = vim.fn.fnamemodify(bufname, ":t")
	local icon = get_icon(filename)

	-- Truncate long filenames
	if #filename > MAX_NAME_LENGTH then
		filename = filename:sub(1, TRUNCATE_TO) .. "…"
	end

	return filename, icon
end

---Render a single tab
---@param tabnr number
---@param is_active boolean
---@return string
local function render_tab(tabnr, is_active)
	local buflist = vim.fn.tabpagebuflist(tabnr)
	local winnr = vim.fn.tabpagewinnr(tabnr)
	local bufnr = buflist[winnr]

	if not bufnr then
		return ""
	end

	local filename, icon = get_buf_info(bufnr)
	local modified = vim.bo[bufnr].modified

	-- Build the tab content
	local title = "   " .. icon .. " " .. filename
	if modified then
		title = "   [+] " .. icon .. " " .. filename
	end
	title = title .. "   "

	-- Select highlight groups based on active state
	local tab_hl = is_active and "%#TabLineActive#" or "%#TabLineInactive#"
	local sep_hl = is_active and "%#TabLineSepActive#" or "%#TabLineSepInactive#"

	-- Build clickable tab with separators
	return string.format(
		"%%%dT%s%s%s%s%s%s%%T",
		tabnr,
		sep_hl,
		SOLID_LEFT_ARROW,
		tab_hl,
		title,
		sep_hl,
		SOLID_RIGHT_ARROW
	)
end

---Render the complete tabline
---@return string
function M.render()
	local ok, result = pcall(function()
		local parts = {}
		local current_tab = vim.fn.tabpagenr()
		local tab_count = vim.fn.tabpagenr("$")

		for tabnr = 1, tab_count do
			local is_active = tabnr == current_tab
			parts[#parts + 1] = render_tab(tabnr, is_active)
		end

		return table.concat(parts) .. "%#TabLineFill#"
	end)

	if not ok then
		return "%#TabLineFill#"
	end
	return result
end

return M
