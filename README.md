# MarkdownView TC Plugin (`wlx` / `wlx64`)

[English](README.md) | [Русский](README.ru.md)

A fast, lightweight, native **Total Commander Lister plugin** (`MarkdownView.wlx` / `MarkdownView.wlx64`) for viewing Markdown documents (`.md`, `.markdown`) via **`F3`** or Quick View (**`Ctrl+Q`**) without relying on heavy external browser engines (WebView2, CEF, etc.).

Built on top of the native VCL components [TMarkdownView](https://github.com/bitmakerneo/TMarkdownView) and [TRichView](https://github.com/bitmakerneo/TRichView).

![MarkdownView TC Plugin Quick View](docs/preview.jpg)

## Features

* **Instant Startup:** Pure native Pascal rendering with zero browser engine overhead — opens `README.md` files in milliseconds.
* **Rich Markdown & GFM Support:** Headings (`#`–`######`), bold, italic, strikethrough, inline code, fenced code blocks, blockquotes, nested lists, horizontal rules, local images, and GitHub Flavored Markdown (GFM) tables with column alignment.
* **Smart Navigation:** Clickable external URLs (opened in default browser), internal `#anchor` links for jumping to headings, and seamless switching between relative local Markdown files (e.g., `[English](README.md) | [Русский](README.ru.md)`).
* **Lister & Context Menu Integration:** Supports `F3` (Lister), `Ctrl+Q` (Quick View), `N` / `P` file switching, `Esc` / `Tab` pass-through, clipboard copy (`Ctrl+C`), native printing (`Ctrl+P` / Lister File → Print), and HTML export via right-click context menu.
* **32-bit & 64-bit Ready:** Available as both `MarkdownView.wlx` (x86, compiled with Delphi 7 / Delphi 13) and `MarkdownView.wlx64` (x64, compiled with Delphi 13).

## Installation in Total Commander

### Automatic Installation (Recommended)
1. Download `MarkdownView_TC_Plugin.zip` (32-bit) or `MarkdownView64_TC_Plugin.zip` (64-bit) from the [Releases](https://github.com/bitmakerneo/MarkdownViewTCPlugin/releases) page.
2. Open the downloaded `.zip` archive directly inside **Total Commander** (press `Enter` on the archive).
3. Confirm the automatic plugin installation prompt (`pluginst.inf`).

### Manual Installation
1. Extract the plugin files into your Total Commander plugins folder (e.g., `%COMMANDER_PATH%\Plugins\wlx\MarkdownView\`).
2. Open **Configuration → Options → Edit/View → Configure internal viewer → LS-Plugins**.
3. Click **Add** and select `MarkdownView.wlx` (or `MarkdownView.wlx64`).

## Project Structure

```text
├── bin/          # Build script (make.cmd) and compiled x86/x64 release archives
├── dcu/          # Intermediate compiled units
├── docs/         # Documentation screenshots
├── src/          # Plugin source code (uWLXPlugin.pas, pluginst.inf)
├── LICENSE       # MIT License
├── MarkdownViewTCPlugin.dpr / .dproj
├── README.md     # English documentation
└── README.ru.md  # Russian documentation
```

## Building from Source

1. Ensure [TMarkdownView](https://github.com/bitmakerneo/TMarkdownView), [TRichView](https://github.com/bitmakerneo/TRichView), and [sgmVersions](https://github.com/bitmakerneo/sgmVersions) are available in your Delphi Search Path.
2. Open `MarkdownViewTCPlugin.dpr` (Delphi 7) or `MarkdownViewTCPlugin.dproj` (Delphi 13) and compile for **Win32** (`.wlx`) and/or **Win64** (`.wlx64`).

## License

Distributed under the MIT License. See `LICENSE` for more information.