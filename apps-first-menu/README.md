# Apps-First Menu

The Omarchy command menu, with a different search order. When you type, **matching applications are listed first**, and menu entries (Install, Setup, Style…) come after a divider. Plain menu entries still show their path, such as *Setup › Audio*, but app rows show just the app name.

In the stock menu, search lists entries from the current submenu first and everything else after them. Apps often ended up below settings with similar names. This version is for people who mostly use the menu as a launcher.

Cloned from Omarchy's built-in `omarchy.menu` (plugin ID `omar.menu`, kinds `menu` and `bar-widget`). The change is in the search sorting in `Menu.qml`.

## Enable

```bash
omarchy plugin enable omar.menu
```

This replaces the menu and adds an optional bar button that opens it.
