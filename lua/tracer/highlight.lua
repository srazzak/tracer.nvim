local config = require("tracer.config")

local M = {}

function M.clear(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()
	vim.api.nvim_buf_clear_namespace(bufnr, config.ns, 0, -1)
end

-- Apply highlights for matches and dim lines
function M.apply(bufnr, matches, ctx)
	bufnr = bufnr or vim.api.nvim_get_current_buf()

	if not matches or not ctx or not ctx.scope_range or not ctx.scope_node or not ctx.token_text then
		return
	end

	local scope_range = ctx.scope_range

	M.clear(bufnr)

	local match_lines = {}
	for _, match in ipairs(matches) do
		for row = match.start_row, match.end_row do
			match_lines[row] = true
		end
	end

	local scope_start_row = scope_range.start_row
	local scope_end_row = scope_range.end_row

	for row = scope_start_row, scope_end_row do
		local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1]
		if line and #line > 0 then
			if match_lines[row] then
			-- Line has a match: we'll apply match highlights separately below
			else
				-- Line has no match: dim the entire line
				vim.api.nvim_buf_set_extmark(bufnr, config.ns, row, 0, {
					end_col = #line,
					hl_eol = true,
					hl_group = "TracerDim",
					priority = config.options.priority.dim,
				})
			end
		end
	end

	for _, match in ipairs(matches) do
		local start_row = match.start_row
		local start_col = match.start_col
		local end_row = match.end_row
		local end_col = match.end_col

		vim.api.nvim_buf_set_extmark(bufnr, config.ns, start_row, start_col, {
			end_row = end_row,
			end_col = end_col,
			hl_group = "TracerMatch",
			priority = config.options.priority.match,
		})
	end

	-- Dim all lines outside scope
	local total_lines = vim.api.nvim_buf_line_count(bufnr)

	for row = 0, scope_start_row - 1 do
		local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1]
		if line and #line > 0 then
			vim.api.nvim_buf_set_extmark(bufnr, config.ns, row, 0, {
				end_col = #line,
				hl_eol = true,
				hl_group = "TracerDim",
				priority = config.options.priority.dim,
			})
		end
	end

	for row = scope_end_row + 1, total_lines - 1 do
		local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1]
		if line and #line > 0 then
			vim.api.nvim_buf_set_extmark(bufnr, config.ns, row, 0, {
				end_col = #line,
				hl_eol = true,
				hl_group = "TracerDim",
				priority = config.options.priority.dim,
			})
		end
	end
end

-- Apply highlights with visual feedback
function M.apply_with_feedback(bufnr, matches, ctx, token_name)
	M.apply(bufnr, matches, ctx)

	if matches and #matches > 0 then
		local scope_type = "scope"
		vim.notify(
			string.format("Tracer: Highlighting %d occurrence(s) of '%s' in %s", #matches, token_name, scope_type),
			vim.log.levels.INFO
		)
	end
end

return M
