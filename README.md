# Midnight Oil

A macOS menu bar lamp that burns oil while you work past bedtime. Pick a bedtime and a lamp size. The lamp burns while the keyboard or mouse is active and pauses after two minutes of inactivity. Your settings and recent history stay on your Mac.

[Download the latest release](https://github.com/16arsal/midnight-oil/releases/latest) · [Installation instructions](#install) · [Browse the Swift source](main.swift)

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

### Download

1. Download **Midnight-Oil.zip** from the [latest release](https://github.com/16arsal/midnight-oil/releases/latest) and unzip it.
2. Move **Midnight Oil.app** to your Applications folder.
3. Open it. macOS will say it can't verify the developer, because the app isn't notarized by Apple yet. Click **Done**.
4. Go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to Midnight Oil. Confirm with your password.

You only do this once. On macOS 14 or earlier you can instead right-click the app, choose **Open**, then **Open** again.

The lantern appears in your menu bar, and the panel opens once so you can see what it does.

### Build it yourself

Needs macOS 13 or later and the Xcode command line tools (`xcode-select --install`).

```bash
git clone https://github.com/16arsal/midnight-oil.git
cd midnight-oil
./build.sh
open "Midnight Oil.app"
```

Move `Midnight Oil.app` to your Applications folder before you turn on Open at login. An app you build yourself opens without the security warning.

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
