# cpp-types.nvim

A Neovim plugin for consolidating shared C++ type definitions into a `Types.h` header. It uses Tree-sitter to find identical definitions, move them, and update the corresponding includes.

## Installation

Requires Neovim 0.11+, the C++ Tree-sitter parser, and Git.

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{ "CatlordReal/cpp-types.nvim" }
```

## Usage

| Command | Description |
| --- | --- |
| `:CppTypes` | Find and consolidate identical duplicate types. |
| `:CppTypes Point Machine Route` | Move the specified types, including types defined only once. |
| `:CppTypeMove` | Move the type under the cursor. |

Press Tab after `:CppTypes ` or `:CppTypeMove ` to complete a type name from saved, supported definitions in the Git project. Add multiple types separated by spaces.

The project is scanned from its Git root. An existing `Types.h` is preserved and appended to; otherwise the header is created. Review the diff, press `a` to apply or `q` to cancel. Original files are backed up before applying.

Conflicting definitions and types with unsupported scopes or dependencies are skipped or rejected. The plugin cannot guarantee C++ semantic equivalence; review the changes and rebuild the project afterwards.

Optional default keybinds (`<leader>rt` and `<leader>rT`):

```lua
require("cpp_types").setup({ keymaps = true })
```
