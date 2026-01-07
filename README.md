# tracer.nvim

A Neovim plugin that intelligently highlights all occurrences of the identifier under your cursor within its enclosing scope, while dimming lines that don't contain the token.

## Demo

When you enable Tracer and place your cursor on a variable, it will:
1. Highlight all occurrences of that variable within the current scope
2. Dim lines in the scope that don't use that variable
3. Update automatically as you move to different identifiers

## Installation

### Requirements

- Neovim >= 0.9.0
- Tree-sitter parser installed for your language (`:TSInstall <language>`)

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "srazzak/tracer.nvim",
  opts = {
    -- Add any additional opts, see below
  },
}
```

## Usage

### Basic Commands

- `:TracerToggle` - Toggle highlight mode on/off
- `:TracerEnable` - Enable highlight mode
- `:TracerDisable` - Disable highlight mode

### Default Keymaps

- `<leader>tt` - Toggle Tracer (works globally)
- `m` - Jump to next match (only when Tracer is active)
- `M` - Jump to previous match (only when Tracer is active)

## Configuration

### Full Configuration Example

```lua
require("tracer").setup({
  keymaps = {
    toggle = "<leader>tt",
    next_match = "m",
    previous_match = "M",
  },
  
  highlights = {
    match = {
      bg = "#4c4c4c",               -- Darker background
      -- Or use foreground: fg = "#ffffff"
    },
    dim = {
      fg = "#555555",               -- More subtle dimming
    },
  },
  
  -- Customize which node types are considered "scopes"
  scope_types = {
    lua = {
      "function_definition",
      "for_statement",
      "while_statement",
      "chunk",
    },
    -- Add more languages as needed
  },
  
  -- Customize which node types are identifiers
  identifier_types = {
    default = { "identifier", "variable_name" },
  },
  
  priority = {
    match = 200,                    -- Extmark priority for matches
    dim = 50,                       -- Extmark priority for dimming
  },
})
```

### Language-Specific Scopes

Tracer comes with sensible defaults for common languages, but you can override them:

```lua
require("tracer").setup({
  scope_types = {
    python = {
      "function_definition",
      "class_definition",
      "for_statement",
      "if_statement",
    },
    rust = {
      "function_item",
      "impl_item",
      "block",
    },
  },
})
```

To see what node types are available for your language, use `:InspectTree` (requires nvim-treesitter).

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.
