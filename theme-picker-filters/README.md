# Theme Picker Filters

Omarchy's theme picker with **filter tabs** above the preview carousel:

| Tab | Shows |
|---|---|
| **Dark** | themes whose `colors.toml` mode is dark |
| **All** | every theme (default) |
| **Light** | light themes |
| **Custom** | themes you made yourself in `~/.config/omarchy/themes/`, not stock ones |

Switch tabs with the mouse or the keyboard: `Ctrl + ←/→` moves between Dark/All/Light, `Ctrl + ↑` jumps to Custom and `Ctrl + ↓` goes back. A theme's mode and origin come from `theme-modes.sh`, which uses `omarchy-theme-list` and `omarchy-theme-color`.

Cloned from Omarchy's built-in image picker (`omarchy.image-picker`), plugin ID `omar.theme-filters`, kind `overlay`. For the image index it still calls Omarchy's own `shell/plugins/image-picker/list.sh`, so that built-in plugin must stay installed.

## Enable

Register the overlay in `~/.config/omarchy/shell.json`:

```json
"plugins": [ { "id": "omar.theme-filters" } ]
```

Then point the menu's theme entry at it in `~/.config/omarchy/extensions/omarchy-menu.jsonc`:

```jsonc
"appearance.theme": {"action": "omarchy-shell shell summon omar.theme-filters '{\"source\":\"themes\"}'"}
```

Now *Style › Theme* (and the `Super + Shift + Ctrl + Space` theme menu) opens the filtered picker.
