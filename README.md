# Midnight Oil

A tiny macOS menu bar app that makes "burning the midnight oil" literal.

Every night your lamp starts with a fixed amount of oil. After your bedtime, every minute you're at the keyboard or mouse burns some of it. When the lamp runs dry, it's time for bed.

![Midnight Oil: the menu bar lantern and the panel in each state](docs/preview.png)

## How it works

- **The lantern** lives in your menu bar. It lights up at bedtime, and its tank shows how much oil is left. While it's lit, the menu bar also shows the time left, for example "1h 13m left".
- **Only real activity burns oil.** If there's been no keyboard or mouse input for 2 minutes, nothing burns. A night runs from your bedtime until 5 AM.
- **Click the lantern** to see tonight's oil, the last seven nights, and the settings:
  - Bedtime: 9 PM to 2 AM, in 30-minute steps.
  - Lamp size: 30 minutes, 1 hour, 2 hours or 3 hours of oil.
  - Open at login.
- **Private.** Everything stays on your Mac in its own preferences. No network, no accounts, no tracking.

## Install

### Build it yourself (recommended)

Needs macOS 13 or later and the Xcode command line tools (`xcode-select --install`).

```bash
git clone https://github.com/16arsal/midnight-oil.git
cd midnight-oil
./build.sh
open "Midnight Oil.app"
```

Move `Midnight Oil.app` to your Applications folder before you turn on Open at login.

### Download

If there's a build on the Releases page, note that it's ad-hoc signed and not notarized. macOS will block it the first time: right-click the app, choose Open, then confirm.

## Keyboard and accessibility

- **Tab** moves between controls.
- **Arrow keys** change the bedtime and lamp size.
- **Space** toggles Open at login.
- **Esc** closes the panel.
- **⌘Q** quits.

Every control has a VoiceOver label.

## Design

Pure black, set in [Inter](https://rsms.me/inter/), with yellow used only for oil. No gradients, no illustration. The full design system is in [DESIGN.md](DESIGN.md), and the product notes are in [PRODUCT.md](PRODUCT.md).

The whole app is one Swift file ([main.swift](main.swift)), with no dependencies. The app icon and the preview image are drawn by the app itself:

```bash
"Midnight Oil.app/Contents/MacOS/MidnightOil" --preview docs   # writes docs/preview.png
```

## License

- **Code:** [MIT](LICENSE).
- **Font:** Inter is bundled under the [SIL Open Font License](fonts/OFL.txt).
