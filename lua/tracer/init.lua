local config = require("tracer.config")
local state = require("tracer.state")
local ts = require("tracer.treesitter")
local highlight = require("tracer.highlight")

local M = {}

-- Setup function (delegated to config)
M.setup = config.setup

-- Update highlights based on current cursor position
local function update_highlights(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  -- Check if mode is active
  if not state.is_active(bufnr) then
    return
  end

  -- Get identifier at cursor
  local node, text = ts.get_identifier_at_cursor(bufnr)

  local buf_state = state.get(bufnr)

  -- If no identifier under cursor, clear highlights
  if not node or not text then
    highlight.clear(bufnr)
    state.update(bufnr, { current_token = nil })
    return
  end

  -- Get language
  local lang = ts.get_language(bufnr)
  if not lang then
    return
  end

  -- Find enclosing scope
  local scope_node = ts.find_enclosing_scope(node, lang)
  if not scope_node then
    highlight.clear(bufnr)
    state.update(bufnr, { current_token = nil })
    return
  end

  -- Update state
  state.update(bufnr, {
    current_token = text,
    current_scope = scope_node,
  })

  local matches = ts.find_matches_in_scope(scope_node, text, bufnr, lang)
  local scope_range = ts.get_scope_range(scope_node)

  state.update(bufnr, {
    matches = matches,
    current_match_index = 1,
  })

  highlight.apply(bufnr, matches, {
    scope_range = scope_range,
    scope_node = scope_node,
    token_text = text,
    lang = lang,
  })
end

-- Enable highlight mode for buffer
function M.enable(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  
  -- Check if treesitter is available
  if not ts.is_available(bufnr) then
    vim.notify("Tracer: Tree-sitter not available for this buffer", vim.log.levels.WARN)
    return
  end
  
  -- Check if already active
  if state.is_active(bufnr) then
    return
  end
  
  -- Mark as active
  state.update(bufnr, { active = true })
  
  -- Create autocommand group for cursor movement
  local group = vim.api.nvim_create_augroup("Tracer_" .. bufnr, { clear = true })
  state.update(bufnr, { autocmd_group = group })
  
  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
    group = group,
    buffer = bufnr,
    callback = function()
      update_highlights(bufnr)
    end,
  })

  if config.options.keymaps.next_match then
    vim.keymap.set("n", config.options.keymaps.next_match, function()
      M.next_match(bufnr)
    end, { buffer = bufnr, desc = "Tracer: Next match" })
  end

  if config.options.keymaps.previous_match then
    vim.keymap.set("n", config.options.keymaps.previous_match, function()
      M.previous_match(bufnr)
    end, { buffer = bufnr, desc = "Tracer: Previous match" })
  end

  update_highlights(bufnr)

  vim.notify("Tracer: Enabled", vim.log.levels.INFO)
end

-- Disable highlight mode for buffer
function M.disable(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  if not state.is_active(bufnr) then
    return
  end

  highlight.clear(bufnr)

  local buf_state = state.get(bufnr)
  
  if config.options.keymaps.next_match then
    pcall(vim.keymap.del, "n", config.options.keymaps.next_match, { buffer = bufnr })
  end
  if config.options.keymaps.previous_match then
    pcall(vim.keymap.del, "n", config.options.keymaps.previous_match, { buffer = bufnr })
  end

  if buf_state.autocmd_group then
    pcall(vim.api.nvim_del_augroup_by_id, buf_state.autocmd_group)
  end

  state.update(bufnr, {
    active = false,
    autocmd_group = nil,
    current_token = nil,
    current_scope = nil,
    matches = nil,
    current_match_index = nil,
  })

  vim.notify("Tracer: Disabled", vim.log.levels.INFO)
end

-- Toggle highlight mode
function M.toggle(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  
  if state.is_active(bufnr) then
    M.disable(bufnr)
  else
    M.enable(bufnr)
  end
end

function M.next_match(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  
  local buf_state = state.get(bufnr)
  if not buf_state.active or not buf_state.matches or #buf_state.matches == 0 then
    return
  end
  
  local cursor = vim.api.nvim_win_get_cursor(0)
  local cursor_row = cursor[1] - 1
  local cursor_col = cursor[2]
  
  local next_idx = nil
  for i, match in ipairs(buf_state.matches) do
    if match.start_row > cursor_row or 
       (match.start_row == cursor_row and match.start_col > cursor_col) then
      next_idx = i
      break
    end
  end
  
  if not next_idx then
    next_idx = 1
  end
  
  local match = buf_state.matches[next_idx]
  vim.api.nvim_win_set_cursor(0, { match.start_row + 1, match.start_col })
  state.update(bufnr, { current_match_index = next_idx })
end

function M.previous_match(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  
  local buf_state = state.get(bufnr)
  if not buf_state.active or not buf_state.matches or #buf_state.matches == 0 then
    return
  end
  
  local cursor = vim.api.nvim_win_get_cursor(0)
  local cursor_row = cursor[1] - 1
  local cursor_col = cursor[2]
  
  local prev_idx = nil
  for i = #buf_state.matches, 1, -1 do
    local match = buf_state.matches[i]
    if match.start_row < cursor_row or 
       (match.start_row == cursor_row and match.start_col < cursor_col) then
      prev_idx = i
      break
    end
  end
  
  if not prev_idx then
    prev_idx = #buf_state.matches
  end
  
  local match = buf_state.matches[prev_idx]
  vim.api.nvim_win_set_cursor(0, { match.start_row + 1, match.start_col })
  state.update(bufnr, { current_match_index = prev_idx })
end

-- Check if active
function M.is_active(bufnr)
  return state.is_active(bufnr)
end

return M
