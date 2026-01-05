# tracer.nvim

A Neovim plugin that intelligently highlights all occurrences of the identifier under your cursor within its enclosing scope, while dimming lines that don't contain the token.

## Features

- **Scope-aware highlighting**: Only highlights tokens within the current scope (function, loop, block, etc.)
- **Tree-sitter powered**: Uses Tree-sitter for accurate syntax understanding
- **Automatic updates**: Highlights update as you move your cursor
- **Multi-language support**: Works with any language that has Tree-sitter support

## Demo

When you enable Tracer and place your cursor on a variable, it will:
1. Highlight all occurrences of that variable within the current scope
2. Dim lines in the scope that don't use that variable
3. Update automatically as you move to different identifiers

## Requirements

- Neovim >= 0.9.0
- Tree-sitter parser installed for your language (`:TSInstall <language>`)

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "srazzak/tracer.nvim",
  opts = {
    -- Default configuration (can be omitted)
    keymaps = {
      toggle = "<leader>tt",      -- Toggle Tracer
    },
    highlights = {
      match = {
        bg = "#3c3836",           -- Background for matching tokens
      },
      dim = {
        fg = "#665c54",           -- Dimmed text color
      },
    },
  },
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "srazzak/tracer.nvim",
  config = function()
    require("tracer").setup({
      -- Your configuration here
    })
  end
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

### Workflow

1. Press `<leader>tt` to enable Tracer mode
2. Move your cursor over any variable, function name, or identifier
5. Press `m` to jump to the next match, `M` for previous
6. Move to a different identifier to highlight it instead
7. Press `<leader>tt` again to disable Tracer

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

### Customizing Highlight Colors

You can also customize highlights via your colorscheme or init.lua:

```lua
vim.api.nvim_set_hl(0, "TracerMatch", { bg = "#2d3743" })
vim.api.nvim_set_hl(0, "TracerDim", { fg = "#4a4a4a" })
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

## Troubleshooting

### "Tree-sitter not available for this buffer"

Make sure you have the Tree-sitter parser installed for your language:

```vim
:TSInstall <language>
```

### Highlights don't appear

1. Check that the file has a recognized filetype: `:set filetype?`
2. Ensure Tree-sitter is working: `:InspectTree`
3. Verify your cursor is on an identifier (not whitespace or operators)

### Colors look wrong

Adjust the highlight colors in your config to match your colorscheme:

```lua
highlights = {
  match = { bg = "#your-color" },
  dim = { fg = "#your-color" },
}
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.
