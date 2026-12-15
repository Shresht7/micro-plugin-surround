# `surround` Plugin

Wraps active text selections in matching character pairs or custom symbols.

It works with multi-cursor selections and preserves selections for stacking pairs.

## Usage

### Auto-Surround

When `surround.auto` is enabled (default: `true`), typing a known surround symbol while text is selected wraps the selection instead of replacing it.

Supported pair symbols:

- `"` `"`
- `'` `'`
- `(` `)`
- `[` `]`
- `{` `}`
- `<` `>`
- `\`` `\``

Notes:

- Typing either the opening or closing symbol of a known pair uses that pair (e.g. `(` or `)` both produce `(...)`).
- The inner text remains selected after wrapping, so surrounds can be stacked (e.g. select `text`, type `(` then `{` to get `({text})`).
- Auto-surround applies when all cursors have selections. If selections are mixed (some cursors selected, others not), normal typing behavior is preserved.

### Command

Use the `surround` command to wrap selections (works across multiple cursors):

    surround
    surround <char>
    surround <open> <close>

- `surround` — wraps with double quotes (`"..."`).
- `surround <char>` — if `<char>` is a known pair symbol, uses that pair; otherwise wraps with `<char>` on both sides.
- `surround <open> <close>` — wraps with custom opening and closing delimiters.

Examples:

    surround
    surround (
    surround "
    surround /* */

If there is no active selection, the command does nothing.

## Options

- `surround.auto` (bool, default: `true`): Enable/disable auto-surround when typing a known pair symbol over a selection.

### Example `settings.json`

```json
{
    "surround.auto": true
}
```
