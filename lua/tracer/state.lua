local M = {}

local buffer_states = {}

function M.get(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  if not buffer_states[bufnr] then
    buffer_states[bufnr] = {
      active = false,
      current_token = nil,
      current_scope = nil,
      autocmd_group = nil,
      matches = {},
      current_match_index = nil,
    }
  end

  return buffer_states[bufnr]
end

-- Set state for a buffer
function M.set(bufnr, state)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  buffer_states[bufnr] = state
end

-- Update specific fields in buffer state
function M.update(bufnr, updates)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local state = M.get(bufnr)
  for key, value in pairs(updates) do
    state[key] = value
  end
end

-- Clear state for a buffer
function M.clear(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  buffer_states[bufnr] = nil
end

-- Check if mode is active for a buffer
function M.is_active(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local state = M.get(bufnr)
  return state.active
end

-- Get current scope from state
function M.get_current_scope(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local state = M.get(bufnr)
  return state.current_scope
end

-- Clean up state when buffer is deleted
vim.api.nvim_create_autocmd("BufDelete", {
  group = vim.api.nvim_create_augroup("TracerStateCleanup", { clear = true }),
  callback = function(ev)
    M.clear(ev.buf)
  end,
})

return M
