# Product

<!-- impeccable:product-schema 1 -->

## Platform

macos

## Users

People who keep working at a Mac late into the night and want a quiet, glanceable signal to stop. The app is meant for public release, so a first-time user must understand the lamp from the app alone.

## Product Purpose

Midnight Oil makes the idiom "burning the midnight oil" literal. Each night the lamp holds a fixed amount of oil. After the user's bedtime, every minute they are active at the keyboard or mouse burns oil; when the lamp runs dry, it is time for bed. Success is fewer and shorter late nights, visible across the week.

## Positioning

It measures actual late-night activity (input after a chosen bedtime), not screen time or app usage, and presents it through one idiom: a lamp with a nightly ration of oil.

## Operating Context

- Lives in the macOS menu bar as a lantern icon; no Dock icon, no main window.
- Glanced at late at night, often in a dim room; opened briefly to check tonight and the week, or to change bedtime and lamp size.
- The menu bar may be light or dark.

## Capabilities and Constraints

- A night runs from bedtime until 5 AM. No input for 2 minutes means nothing burns.
- Bedtime: 9:00 PM to 2:00 AM in 30-minute steps (default 11:00 PM). Lamp holds 30m, 1h, 2h or 3h (default 2h). Open at login toggle.
- Shows tonight (burned, oil left) and the last seven nights; keeps 35 days of history, stored locally only. No network, no accounts.
- One Swift file, AppKit, no dependencies, macOS 13 or later.
- Open decision: distribution signing (Developer ID and notarization) for public release.

## Brand Commitments

- Name: Midnight Oil. Voice: plain and warm, idiom-literal ("Out of oil", "Lamp's full").
- Visual direction (user, final): pure black and minimal; yellow is used only for oil. Earlier rejected: a storybook rendition and a warm-umber monotone.
- No gradients anywhere. The user dislikes them.
- All text in Inter (bundled in the app, SIL Open Font License, fonts/OFL.txt).
- Menu bar icon: a hurricane lantern (black on light menu bars, white on dark) whose glass and tank glow yellow with tonight's oil.
- Earlier references (flat fan-art patterns, a printed card, a black lantern glowing yellow) inform flatness and the lantern only; no franchise imagery.

## Evidence on Hand

None yet: no users, reviews or usage data. Do not invent any.

## Product Principles

1. One glance answers "should I stop now?"
2. The idiom is the interface: lamp, oil and burning are the real mechanics, not decoration.
3. Honest numbers: nights before the app was installed are never shown as good nights.
4. Private by default: nothing leaves the Mac.

## Accessibility & Inclusion

Public release: VoiceOver labels for the menu bar item and every panel control, full keyboard operation of the panel, and text contrast of at least 4.5:1.
