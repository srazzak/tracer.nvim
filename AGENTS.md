# Agent Guidelines for tracer.nvim

Neovim plugin for scope-aware identifier highlighting using Tree-sitter.

## Project Overview

- **Language**: Lua (Neovim plugin)
- **Purpose**: Highlight identifier occurrences within their enclosing scope
- **Requirements**: Neovim >= 0.9.0, Tree-sitter support

## Project Structure

```
tracer.nvim/
├── lua/tracer/
│   ├── init.lua         # Main entry point, core functionality
│   ├── config.lua       # Configuration and defaults
│   ├── state.lua        # Buffer state management
│   ├── treesitter.lua   # Tree-sitter integration
│   └── highlight.lua    # Extmark-based highlighting
├── plugin/
│   └── tracer.lua       # Plugin initialization, user commands
└── README.md            # User documentation
```

## Code Style

- **Module pattern**: Files return table `M`, use `local function` before `M` for internals
- **Indentation**: 2 spaces
- **Naming**: snake_case for functions/variables, `M.func_name` for public API
- **Buffer param pattern**: `bufnr = bufnr or vim.api.nvim_get_current_buf()`
- **Error handling**: Use `pcall` for Tree-sitter ops, `vim.notify()` for user errors
- **Imports**: Store requires in local vars at file top
- **Neovim APIs**: Prefer `vim.api`, `vim.keymap.set` over legacy

## Tree-sitter Integration

- Always use `pcall` for Tree-sitter operations that might fail
- Get node at cursor with `vim.treesitter.get_node()`
- Use `node:parent()` for scope walking
- Parse queries with `vim.treesitter.query.parse(lang, query_string)`
- Ranges are 0-indexed, end-exclusive

## Configuration Management

- Deep merge: `vim.tbl_deep_extend("force", {}, defaults, opts or {})`
- Support per-language overrides with `default` fallback
- Use getter functions for language-specific config

## State Management

- Store state in buffer-indexed table
- Clean up on `BufDelete` autocommand
- Lazy initialization on first access

## Common Tasks

**Add language support**: Add scope/identifier types to `lua/tracer/config.lua`

**Modify highlights**: Edit `lua/tracer/highlight.lua` (extmark-based)

**Change keymaps**: 
- Global: `plugin/tracer.lua`
- Buffer-local: `lua/tracer/init.lua` in `M.enable()`

## Performance

- Clear extmarks by namespace for efficiency
- Use limited query ranges (scope bounds)
- Check state changes before recomputing
