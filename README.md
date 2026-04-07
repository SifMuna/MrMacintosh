# Mr. Macintosh

A macOS menu bar app that brings Steve Jobs' unrealized Easter egg to life.

In 1982, Jobs envisioned a tiny man who would randomly appear in Macintosh menus — leaning against the side, waving, winking — then vanish. It was never shipped due to ROM size constraints. This is a modern take on that idea.

## What it does

Mr. Macintosh runs silently in the menu bar. After enough clicks in the menu bar, a small animated figure slides in, waves at you, winks, then disappears.

![Mr. Macintosh waving](screenshot.png)

## Requirements

- macOS 13 or later
- Xcode Command Line Tools (`xcode-select --install`)

## Installation

```bash
git clone https://github.com/SifMuna/MrMacintosh.git
cd MrMacintosh
./build-app.sh
cp -r MrMacintosh.app /Applications/
open /Applications/MrMacintosh.app
```

## Usage

Mr. Macintosh appears automatically after a number of menu bar clicks (default: 200). You can also summon him on demand or adjust the trigger frequency from the menu bar icon.

**To add to Login Items:** System Settings → General → Login Items & Extensions → + → select MrMacintosh.app

**If the menu bar icon is hidden:** double-click MrMacintosh.app to restore it.

## Settings

Click the menu bar icon to access:

- **Summon Now** — trigger Mr. Macintosh immediately
- **Settings** — adjust how many menu bar clicks trigger an appearance (1–1000)
- **Hide Menu Bar Icon** — run invisibly in the background

## History

The original Mr. Macintosh was conceived by Steve Jobs in February 1982. He described it as "a mysterious little man who lives inside each Macintosh. He pops up every once in a while, when you least expect it, and then winks at you and disappears again." Artist Jean-Michel Folon was commissioned to design the character, but the feature was cut because the bitmap images wouldn't fit in the Mac's 64KB ROM.

More at [folklore.org](https://www.folklore.org/Mister_Macintosh.html).

## License

MIT
