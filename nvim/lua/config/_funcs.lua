local M = {}

-- Close the current buffer (but not the window containing said buffer).
-- Basically the "CTRL+W" functionality of most editors and browsers).
M.close_buffer = function()
	local current_buf = vim.api.nvim_get_current_buf()

	-- If the current buffer is modified, refuse to close it.
	-- Use :bd! behavior only if you actually want to lose changes like a maniac.
	if vim.bo[current_buf].modified then
		vim.notify("Buffer has unsaved changes", vim.log.levels.WARN)
		return
	end

	local alternate_buf = vim.fn.bufnr("#")

	if
		alternate_buf > 0
		and alternate_buf ~= current_buf
		and vim.api.nvim_buf_is_valid(alternate_buf)
		and vim.bo[alternate_buf].buflisted
	then
		vim.api.nvim_set_current_buf(alternate_buf)
	else
		vim.cmd("enew")
	end

	local ok, err = pcall(vim.api.nvim_buf_delete, current_buf, {
		force = false,
	})

	if not ok then
		vim.notify("Could not close buffer: " .. err, vim.log.levels.WARN)
	end
end

M.move_line_down = function()
	local n = vim.v.count > 0 and vim.v.count or vim.wo.scroll
	vim.cmd("normal! " .. n .. "j")
end

M.move_line_up = function()
	local n = vim.v.count > 0 and vim.v.count or vim.wo.scroll
	vim.cmd("normal! " .. n .. "k")
end

M.toggle_outline = function()
	local outline = require("outline")
	local minimap = require("mini.map")

	-- If the outline is open, close it, and open the minimap
	if outline.is_open() then
		outline.close()
		minimap.open()
	-- Vice-versa
	else
		outline.open()
		minimap.close()
	end
end

-- Custom version of Snack's "qflist", which fixes quicklist opening files between the filebrowser and the quicklist.
M.send_to_quicklist = function()
	local picker = Snacks.picker()
	if not picker then
		return
	end
	local main = picker.main
	Snacks.picker.actions.qflist_all(picker)
	M.ensure_normal_win(main)
end

-- Sets the scroll size (how many lines to scroll using CTRL-U and CTRL-D).
-- Defaults to 15 lines, but shrinks that when the window is too small,
-- since we get errors if we set it to a value higher than the window can actually show.
M.on_scroll = function()
	local height = vim.api.nvim_win_get_height(0)

	-- scroll must be at least 1 and should not exceed the window height
	vim.opt_local.scroll = math.max(1, math.min(15, height - 1))
end

-- Enable/disable images, especially when viewing Markdown files.
M.toggle_images = function()
	local image = require("image")

	if image.is_enabled() then
		image.disable()
	else
		image.enable()
	end
end

M.ensure_normal_win = function(win)
	if win and vim.api.nvim_win_is_valid(win) then
		local buf = vim.api.nvim_win_get_buf(win)
		if vim.bo[buf].buftype == "nofile" then
			local empty = vim.api.nvim_create_buf(false, false) -- unlisted
			vim.bo[empty].bufhidden = "wipe"
			vim.api.nvim_win_set_buf(win, empty)
		end
	end
end

M.toggle_oil = function()
	require("oil").toggle_float()
end

-- Toggle diagnostics between everything and errors-only.
M.toggle_diag_severity = function()
	local vt = vim.diagnostic.config().virtual_text

	local lvl = vt.severity.min
	if lvl == vim.diagnostic.severity.ERROR then
		lvl = vim.diagnostic.severity.HINT
		vim.notify("Diag level HINT")
	else
		lvl = vim.diagnostic.severity.ERROR
		vim.notify("Diag level ERROR")
	end

	vim.diagnostic.config({
		virtual_text = vim.tbl_extend("force", vt, { severity = { min = lvl } }),
	})
end

return M
