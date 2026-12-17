# Omarchy Plugins

Four QML plugins for the [Omarchy](https://github.com/omacom/omarchy) shell (Quickshell). Two of them are new. The other two are modified versions of Omarchy's own plugins.

| Plugin | Folder | Plugin ID | What it does |
|---|---|---|---|
| **Dock Bar** | [`dock-bar/`](dock-bar) | `omar.bar` | The Omarchy status bar with macOS Dock-style magnification for the bottom-right widgets |
| **Apps-First Menu** | [`apps-first-menu/`](apps-first-menu) | `omar.menu` | The Omarchy menu, but search shows matching apps first, before menu entries |
| **Theme Picker Filters** | [`theme-picker-filters/`](theme-picker-filters) | `omar.theme-filters` | The theme picker with **Dark / All / Light / Custom** filter tabs |
| **Tmux Session Picker** | [`tmux-sessions/`](tmux-sessions) | `omar.tmux-session` | A keyboard picker that lists tmux sessions and opens, creates or kills them |

## Install

```bash
git clone https://github.com/ProgLinear/omarchy-plugins.git
cd omarchy-plugins
./install.sh                   # all four plugins
./install.sh tmux-sessions     # or only the ones you name
```

`install.sh` copies each folder to `~/.config/omarchy/plugins/<plugin-id>/`, validates it and rescans the shell. If a plugin with that ID is already there, it is moved to a `.bak` folder first. To finish setting up a plugin, follow the steps in its own README: enabling it, binding a key or adding a menu entry.

`omarchy plugin add <git-url>` takes repositories that hold a single plugin, so it cannot install from this repository.

## Requirements

- Omarchy with the Quickshell-based `omarchy-shell` (tested on Omarchy 4.6)
- `tmux` for the Tmux Session Picker

## License

MIT. Dock Bar, Apps-First Menu and Theme Picker Filters started as clones of Omarchy's built-in plugins (`omarchy.bar`, `omarchy.menu`, `omarchy.image-picker`). Omarchy is also MIT-licensed. See [LICENSE](LICENSE).
