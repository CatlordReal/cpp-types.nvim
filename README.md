# cpp-types.nvim

A Neovim plugin for consolidating shared C++ type definitions into a `Types.h` header. It uses Tree-sitter to find duplicate or shared types, inspect include relationships, move definitions, and update includes.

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
| `:CppTypesSuggest` | Inspect shared types, their dependencies and include cycles. |

Press Tab after `:CppTypes ` or `:CppTypeMove ` to complete a type name from saved, supported definitions in the Git project. Add multiple types separated by spaces.

In the suggestions view, press Enter on one or more candidates, then `a` to preview their dependency-ordered changes. A shared type need not have duplicates. Include cycles are reported for manual review, not automatically broken.

The project is scanned from its Git root. An existing `Types.h` is preserved and appended to; otherwise the header is created. Review the diff, press `a` to apply or `q` to cancel. Original files are backed up before applying.

Old headers remain available for compatibility. Unconditional includes of forwarding-only headers may be replaced with direct `Types.h` includes; guards, macros, function declarations, other includes and conditional references are retained. New and unguarded forwarding headers receive `#pragma once`; existing traditional guards remain intact.

Conflicting definitions and types with unsupported scopes or dependencies are skipped or rejected. The plugin cannot guarantee C++ semantic equivalence; review the changes and rebuild the project afterwards.

Optional default keybinds (`<leader>rt` and `<leader>rT`):

```lua
require("cpp_types").setup({ keymaps = true })
```
