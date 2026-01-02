local config = require("tracer.config")

local M = {}

-- Get the identifier node under cursor
function M.get_identifier_at_cursor(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()

	-- Check if treesitter parser exists
	local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
	if not ok or not parser then
		return nil, nil
	end

	local lang = parser:lang()
	local identifier_types = config.get_identifier_types(lang)

	local node = vim.treesitter.get_node()
	if not node then
		return nil, nil
	end

	local node_type = node:type()
	if not vim.tbl_contains(identifier_types, node_type) then
		return nil, nil
	end

	local text = vim.treesitter.get_node_text(node, bufnr)

	return node, text
end

-- Find the enclosing scope for a node
function M.find_enclosing_scope(node, lang)
	if not node then
		return nil
	end

	local scope_types = config.get_scope_types(lang)

	local current = node
	while current do
		local node_type = current:type()
		if vim.tbl_contains(scope_types, node_type) then
			return current
		end
		current = current:parent()
	end

	return nil
end

-- Build query string from identifier types (without predicate - we filter manually)
local function build_query_string(identifier_types)
	local patterns = {}
	for _, id_type in ipairs(identifier_types) do
		local pattern = string.format("(%s) @ident", id_type)
		table.insert(patterns, pattern)
	end

	return table.concat(patterns, "\n")
end

-- Check if a node is within an excluded context
local function is_in_excluded_context(node, excluded_contexts)
	local parent = node:parent()
	while parent do
		local parent_type = parent:type()
		for _, excluded_type in ipairs(excluded_contexts) do
			if parent_type == excluded_type then
				return true
			end
		end
		parent = parent:parent()
	end
	return false
end

-- Find all matching identifiers within a scope node
function M.find_matches_in_scope(scope_node, identifier_text, bufnr, lang)
	if not scope_node or not identifier_text then
		return {}
	end

	bufnr = bufnr or vim.api.nvim_get_current_buf()

	local identifier_types = config.get_identifier_types(lang)
	local excluded_contexts = config.get_excluded_contexts(lang)

	local query_string = build_query_string(identifier_types)

	local ok, query = pcall(vim.treesitter.query.parse, lang, query_string)
	if not ok then
		return {}
	end

	local matches = {}
	local start_row, _, end_row, _ = scope_node:range()

	for id, match_node, metadata in query:iter_captures(scope_node, bufnr, start_row, end_row + 1) do
		local text = vim.treesitter.get_node_text(match_node, bufnr)

		if text == identifier_text then
			if not is_in_excluded_context(match_node, excluded_contexts) then
				local match_start_row, match_start_col, match_end_row, match_end_col = match_node:range()
				table.insert(matches, {
					start_row = match_start_row,
					start_col = match_start_col,
					end_row = match_end_row,
					end_col = match_end_col,
					node = match_node,
				})
			end
		end
	end

	return matches
end

-- Get scope range (start and end row)
function M.get_scope_range(scope_node)
	if not scope_node then
		return nil
	end

	local start_row, _, end_row, _ = scope_node:range()
	return {
		start_row = start_row,
		end_row = end_row,
	}
end

-- Get language for buffer
function M.get_language(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()

	local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
	if not ok or not parser then
		return nil
	end

	return parser:lang()
end

-- Check if treesitter is available for buffer
function M.is_available(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()

	local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
	return ok and parser ~= nil
end

return M
