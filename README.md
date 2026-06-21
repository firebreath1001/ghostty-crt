# ghostty-crt

A [Ghostty](https://ghostty.org) terminal config with a retro **CRT monitor** look — screen curvature, scanlines, phosphor glow, and flicker — built on the Tokyo Night palette.

## Features

- 🖥️ **CRT shader** (`shaders/crt.glsl`) — curvature, scanlines, phosphor mask, glow, and flicker. Tune the constants at the top of the shader and reload with `Ctrl+Shift+,`.
- 🎨 **Tokyo Night** palette (manual) with an optional Monokai Remastered theme in `auto/`.
- ✍️ **JetBrains Mono** with ligatures (`calt`, `liga`, `ss01`) and bold-is-bright.
- 🪟 **Minimal chrome** — window decorations and tab bar hidden, fullscreen on launch.
- ⚡ **Quick terminal** — drop-down terminal toggled with a global hotkey.

## Keybindings

| Shortcut | Action |
| --- | --- |
| `Ctrl+Shift+D` | Toggle window decorations (title bar / controls) — *Linux only* |
| `Ctrl+Shift+O` | Open the tab overview (tab bar is hidden) |
| `Ctrl+` `` ` `` | Toggle the drop-down quick terminal (global) |
| `Ctrl+Shift+,` | Reload config |

## Install

> Requires Ghostty 1.3.x or newer.

```sh
git clone https://github.com/<your-username>/ghostty-crt.git ~/.config/ghostty
```

Or copy individual files into your existing `~/.config/ghostty/`. The main file is `config.ghostty`; the CRT effect lives in `shaders/crt.glsl`.

To start clean instead of overwriting your config, clone elsewhere and copy the bits you want.

## License

Released into the public domain under [The Unlicense](LICENSE).
