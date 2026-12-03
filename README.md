<h1 align="center">QuickOCR</h1>

<p align="center">
  Press Option+S, drag over any part of your screen, and the Chinese or English text is on your clipboard.
</p>

## The problem

Some screenshot tools offer OCR that does not read Chinese. Retyping text from images, videos or locked documents is slow.

## What this does

QuickOCR is a small menu bar app for macOS:

- **Option+S** opens the standard macOS selection crosshair.
- Text in the selected region is recognised (Traditional Chinese, Simplified Chinese and English) and copied to the clipboard.
- A sound and an "OCR ✓" label in the menu bar confirm success. Press Esc to cancel.

## Install

Needs the Xcode Command Line Tools (`xcode-select --install`). Tested only on macOS 26.1 on Apple silicon.

```bash
git clone https://github.com/felixt-io/QuickOCR.git
cd QuickOCR
./scripts/install.sh
```

Then allow QuickOCR under System Settings > Privacy & Security > Screen & System Audio Recording, and reopen the app. To start it at login, add it under System Settings > General > Login Items.

## Uninstall

```bash
./scripts/uninstall.sh
```

## How it works

- `screencapture -i` saves the selected region to a temporary file.
- Apple's Vision framework recognises the text on your Mac.
- The temporary image is deleted after recognition. Leftovers from an interrupted run are removed at the next launch.

## Custom icon

No icon is included. To add your own, use a square transparent PNG:

```bash
swift src/make-icon.swift my-icon.png QuickOCR.iconset
iconutil -c icns QuickOCR.iconset -o QuickOCR.icns
./scripts/install.sh
```

## Things to be aware of

- Recognised text goes to the clipboard, where clipboard history tools or Universal Clipboard may keep or sync it.
- The app is signed ad-hoc and not notarised. After rebuilding you may need to grant Screen Recording permission again.
- Small or blurry text may be recognised less accurately. Some punctuation may come out full-width.
- The shortcut is fixed at Option+S. To change it, edit `src/main.swift`.

## Disclaimer

macOS is a trademark of Apple Inc. QuickOCR is an independent project, not affiliated with or endorsed by Apple. It is provided "as is", without warranty of any kind, as set out in the [MIT License](LICENSE).
