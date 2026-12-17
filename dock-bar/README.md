# Dock Bar

The Omarchy status bar with **macOS Dock-style magnification** for the widgets in the bottom-right corner. It makes those small icons easier to see and click.

- The widget under the pointer grows to 130%. Its neighbours grow a little less the farther they are from it.
- A widget stays enlarged while its popup panel is open, and shrinks back when the panel closes.
- Each widget slot keeps its size and the icon scales inside it, so the bar layout does not shift and click targets grow with the artwork.
- The 160 ms animation follows Omarchy's animation-speed setting.
- Magnification only runs when the bar is at the **bottom** edge, and only in its **right** section. Everywhere else it behaves like the stock bar.

Cloned from Omarchy's built-in `omarchy.bar` (plugin ID `omar.bar`, kind `bar`). Every change is in `Bar.qml`.

## Enable

```bash
omarchy plugin enable omar.bar
omarchy bar position bottom
```

To go back to the stock bar, run `omarchy plugin enable omarchy.bar`.
