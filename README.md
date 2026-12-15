# `surround` - mirco plugin

A [micro][micro-github] plugin for surrounding selected text with matching character pairs or custom symbols.

## Features

- **Auto-Surround**: Type a surround symbol (like `(` or `"`) while text is selected to wrap it instead of replacing it.
- **Command**: Use the `surround` command to wrap selected text with built-in or custom symbols. (e.g. `surround | |`)
- **Multi-Cursor**: Works with multiple cursors at once.
- **Stackable Surrounds**: The inner selection is preserved after wrapping, so you can stack multiple layers.

## Installation

1. Clone the repository into micro's plugin directory (``~/.config/micro/plug/``)
2. Restart micro to reload plugins.
3. Profit?


## Usage

### Auto-Surround

When `surround.auto` is enabled (default: `true`), selecting text and typing a known surround symbol wraps the selection.

Supported symbol pairs:
- `"` `"`
- `'` `'`
- `(` `)`
- `[` `]`
- `{` `}`
- `<` `>`
- `` ` `` `` ` ``

Typing either the opening or closing symbol of a known pair uses that pair (e.g. `(` or `)` both produce `(...)`)

The wrapped text remains selected after insertion, so surrounds can be stacked:

1. Select `text`
2. Type `(` -> `(text)`
3. Type `{` -> `{(text)}`

### Command

Use the `surround` command to wrap selection with arbitrary symbols of your choice:

```
surround
surround <char>
surround <open> <close>
```

- `surround` - wraps with default pair (double-quotes). `"..."`
- `surround <char>` - if `<char>` is a known pair, uses that pair; otherwise wraps the `<char>` on both sides.
- `surround <open> <close>` - wraps with the specified opening and closing symbols.

Examples:

```
surround
surround (
surround **
surround /* */
```

If there are no active selections, the command does nothing.

### Options

| Option          | Type   | Default | Description                  |
| --------------- | ------ | ------- | ---------------------------- |
| `surround.auto` | `bool` | `true`  | Enable auto-surround feature |

Example settings.json:

```json
{
    "surround.auto": true
}
```

---

## Reference

- [Micro Plugin Docs][micro-plugin-docs]
- [Micro Built-ins](https://github.com/micro-editor/micro/tree/master/runtime)
- [Updated Plugins for Micro v2](https://github.com/micro-editor/updated-plugins)
- [micro-plugin-dev][micro-plugin-dev]

[micro-github]: https://github.com/micro-editor/micro
[micro-plugin-docs]: https://github.com/micro-editor/micro/blob/master/runtime/help/plugins.md
[micro-plugin-dev]: https://github.com/Shresht7/micro-plugin-dev
[Lua-Extension]: https://marketplace.visualstudio.com/items?itemName=sumneko.lua
