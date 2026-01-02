-- Prevent loading twice
if vim.g.loaded_tracer then
	return
end
vim.g.loaded_tracer = 1

vim.api.nvim_create_user_command("TracerToggle", function()
	require("tracer").toggle()
end, {
	desc = "Toggle Tracer highlight mode",
})

vim.api.nvim_create_user_command("TracerEnable", function()
	require("tracer").enable()
end, {
	desc = "Enable Tracer highlight mode",
})

vim.api.nvim_create_user_command("TracerDisable", function()
	require("tracer").disable()
end, {
	desc = "Disable Tracer highlight mode",
})

vim.defer_fn(function()
	local config = require("tracer.config")

	if config.loaded and config.options.keymaps.toggle then
		vim.keymap.set("n", config.options.keymaps.toggle, function()
			require("tracer").toggle()
		end, { desc = "Toggle Tracer" })
	end
end, 100)
