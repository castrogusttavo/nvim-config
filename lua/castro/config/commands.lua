vim.api.nvim_create_user_command("ToggleFormatter", function()
	require("castro.utils.editor").toggle_formatter()
end, { desc = "Liga/desliga o formatador no buffer atual" })
