# Tmux Session Picker

A keyboard-driven popup that lists your **tmux sessions** and opens the one you choose in a terminal.

The list order:

1. **The default session (`Work`)**: attached if it is running, created if it is not
2. **Other running sessions**, most recently active first, each with its window count and whether it is attached
3. **New session**: starts a fresh, unnamed tmux session

| Key | Action |
|---|---|
| `↑ ↓` / `j k` / `Tab` | move |
| `1`–`9` | open that row directly |
| `Enter` | open |
| `Shift + Del` | kill the selected session (asks: `Enter`/`Y` yes, `Esc`/`N` no) |
| `Esc` | close |

Session names go to tmux as plain arguments, never through a shell. Attaching uses `=name`, so tmux matches the exact name and not a prefix. The popup uses the menu's theme colors, so it fits whichever Omarchy theme you use.

To change the default session, edit `DEFAULT_SESSION` in `Model.js`.

Plugin ID `omar.tmux-session`, kind `overlay`.

## Enable

Register the overlay in `~/.config/omarchy/shell.json`:

```json
"plugins": [ { "id": "omar.tmux-session" } ]
```

Bind a key in `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + ALT + RETURN", "Tmux sessions", { panel = "omar.tmux-session" })
```
