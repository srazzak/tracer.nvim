local M = {}

M.ns = vim.api.nvim_create_namespace("tracer")

-- Internal state
M.options = {}
M.loaded = false

local defaults = {
	keymaps = {
		toggle = "<leader>tt",
		next_match = "m",
		previous_match = "M",
	},

	highlights = {
		match = {
			bg = "#3c3836", -- Background for matching tokens
		},
		dim = {
			fg = "#665c54", -- Dimmed text color
			blend = 30, -- Blend with background for better visibility
		},
	},

	-- Scope types to recognize (per language, with fallback defaults)
	scope_types = {
		default = {
			"program",
			"source_file",
			"chunk",
			"function_definition",
			"function_declaration",
			"method_definition",
			"arrow_function",
		},
		-- Language-specific overrides
		lua = {
			"chunk",
			"function_definition",
			"function_declaration",
		},
		python = {
			"module",
			"function_definition",
		},
		javascript = {
			"program",
			"function_declaration",
			"function",
			"arrow_function",
			"method_definition",
		},
		typescript = {
			"program",
			"function_declaration",
			"function",
			"arrow_function",
			"method_definition",
		},
		tsx = {
			"program",
			"function_declaration",
			"function",
			"arrow_function",
			"method_definition",
		},
		jsx = {
			"program",
			"function_declaration",
			"function",
			"arrow_function",
			"method_definition",
		},
		c = {
			"translation_unit",
			"function_definition",
		},
		cpp = {
			"translation_unit",
			"function_definition",
		},
		rust = {
			"source_file",
			"function_item",
			"impl_item",
		},
		go = {
			"source_file",
			"function_declaration",
			"method_declaration",
		},
	},

	-- Node types that are considered "identifiers" to highlight
	identifier_types = {
		default = {
			"identifier",
			"variable_name",
			"property_identifier",
			"shorthand_property_identifier",
			"shorthand_property_identifier_pattern",
		},
		-- Language-specific overrides
		typescript = {
			"identifier",
			"property_identifier",
			"shorthand_property_identifier",
			"shorthand_property_identifier_pattern",
		},
		tsx = {
			"identifier",
			"property_identifier",
			"shorthand_property_identifier",
			"shorthand_property_identifier_pattern",
		},
		javascript = {
			"identifier",
			"property_identifier",
			"shorthand_property_identifier",
		},
		jsx = {
			"identifier",
			"property_identifier",
			"shorthand_property_identifier",
		},
	},

	-- Node types to exclude (identifiers within these won't be highlighted)
	excluded_contexts = {
		default = {},
		-- Language-specific overrides possible
		typescript = {},
	},

	-- Priority for extmarks (higher = on top)
	priority = {
		match = 200,
		dim = 150,
	},
}

function M.setup_highlights()
	local match_opts = M.options.highlights.match
	local dim_opts = M.options.highlights.dim

	vim.api.nvim_set_hl(0, "TracerMatch", match_opts)
	vim.api.nvim_set_hl(0, "TracerDim", dim_opts)
end

function M.setup(opts)
	if vim.api.nvim_get_vvar("vim_did_enter") == 0 then
		vim.defer_fn(function()
			M._setup(opts)
		end, 0)
	else
		M._setup(opts)
	end
end

function M._setup(opts)
	M.options = vim.tbl_deep_extend("force", {}, defaults, opts or {})

	M.setup_highlights()

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("TracerHighlights", { clear = true }),
		callback = function()
			M.setup_highlights()
		end,
	})

	M.loaded = true
end

-- Get scope types for a given language
function M.get_scope_types(lang)
	local scope_types = M.options.scope_types[lang] or M.options.scope_types.default
	return scope_types
end

-- Get identifier types for a given language
function M.get_identifier_types(lang)
	local identifier_types = M.options.identifier_types[lang] or M.options.identifier_types.default
	return identifier_types
end

-- Get excluded contexts for a given language
function M.get_excluded_contexts(lang)
	local excluded = M.options.excluded_contexts[lang] or M.options.excluded_contexts.default
	return excluded
end

return M
