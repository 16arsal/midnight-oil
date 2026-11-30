---
name: Midnight Oil
description: A menu bar lantern whose oil burns while you work past bedtime.
colors:
  ground: "#000000"
  track: "#1C1C1C"
  hairline: "#262626"
  raised: "#2A2A2A"
  off: "#3A3A3A"
  outline: "#6E6E6E"
  dim: "#8C8C8C"
  ink: "#FFFFFF"
  oil: "#F5C54A"
typography:
  display:
    fontFamily: "Inter"
    fontSize: "64pt"
    fontWeight: 300
    letterSpacing: "-0.04em"
    fontFeature: "tnum"
    fontVariation: "'wght' 300"
  display-unit:
    fontFamily: "Inter"
    fontSize: "19.2pt"
    fontWeight: 400
    fontVariation: "'wght' 400"
  headline:
    fontFamily: "Inter"
    fontSize: "15pt"
    fontWeight: 500
    fontVariation: "'wght' 500"
  title:
    fontFamily: "Inter"
    fontSize: "13pt"
    fontWeight: 500
    fontVariation: "'wght' 500"
  body:
    fontFamily: "Inter"
    fontSize: "13.5pt"
    fontWeight: 400
    fontVariation: "'wght' 400"
  body-value:
    fontFamily: "Inter"
    fontSize: "13.5pt"
    fontWeight: 500
    fontFeature: "tnum"
    fontVariation: "'wght' 500"
  detail:
    fontFamily: "Inter"
    fontSize: "12.5pt"
    fontWeight: 400
    fontVariation: "'wght' 400"
  label:
    fontFamily: "Inter"
    fontSize: "12.5pt"
    fontWeight: 500
    fontFeature: "tnum"
    fontVariation: "'wght' 500"
  caption:
    fontFamily: "Inter"
    fontSize: "12pt"
    fontWeight: 400
    fontFeature: "tnum"
    fontVariation: "'wght' 400"
  day:
    fontFamily: "Inter"
    fontSize: "11pt"
    fontWeight: 400
    fontVariation: "'wght' 400"
  day-value:
    fontFamily: "Inter"
    fontSize: "10.5pt"
    fontWeight: 400
    fontFeature: "tnum"
    fontVariation: "'wght' 400"
rounded:
  gauge: "2pt"
  bar: "4pt"
  control: "6pt"
  panel: "12pt"
  pill: "999pt"
spacing:
  gap-sm: "8pt"
  gap-md: "14pt"
  gutter: "22pt"
  row: "36pt"
components:
  panel:
    backgroundColor: "{colors.ground}"
    textColor: "{colors.ink}"
    rounded: "{rounded.panel}"
    padding: "18pt 22pt"
    width: "320pt"
    height: "486pt"
  oil-gauge:
    backgroundColor: "{colors.track}"
    rounded: "{rounded.gauge}"
    height: "4pt"
  oil-gauge-fill:
    backgroundColor: "{colors.oil}"
    rounded: "{rounded.gauge}"
    height: "4pt"
  week-bar:
    backgroundColor: "{colors.track}"
    rounded: "{rounded.bar}"
    width: "8pt"
    height: "46pt"
  week-bar-fill:
    backgroundColor: "{colors.oil}"
    rounded: "{rounded.bar}"
    width: "8pt"
  segmented:
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    width: "42pt"
    height: "26pt"
  segmented-selected:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.ground}"
  segmented-hover:
    backgroundColor: "{colors.raised}"
  stepper-button:
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
    size: "24pt"
  stepper-button-disabled:
    textColor: "{colors.off}"
  switch:
    textColor: "{colors.dim}"
    rounded: "{rounded.pill}"
    width: "40pt"
    height: "22pt"
  switch-on:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.ground}"
  row-button:
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.control}"
    height: "30pt"
  row-button-hover:
    backgroundColor: "{colors.raised}"
---

# Design System: Midnight Oil

## Overview

**Creative North Star: "The Only Light in the Room"**

A pure black panel in a dark room, where the single colour on screen is the oil itself. Everything else is white, grey or black ink on a #000000 ground, drawn flat in code with no gradients and no ornament. The figure for the oil left tonight is the largest thing on the surface; how much yellow remains is the answer at a glance, before any text is read.

The system is quiet and dense: a 320pt panel, one large light numeral, short plain lines of Inter, thin outlined controls that fill white when chosen. Depth is almost absent; the panel floats on the system window shadow and is otherwise flat. The lantern (menu bar icon and app icon) is the one drawn figure, built from flat strokes and fills on a 20 x 22 grid, its glass and tank glowing yellow with tonight's oil.

Visual rejections confirmed by the user: gradients anywhere, a storybook rendition, a warm-umber monotone, franchise imagery.

**Key Characteristics:**
- Black ground, white and grey ink, yellow reserved for oil.
- Inter throughout, bundled, with tabular numerals on every number.
- One 64pt light figure with small grey units dominates the first glance.
- Flat shapes, rounded ends, hairline structure; no gradients, no textures.
- Selected and on states fill white; hover lifts to a near-black grey.

## Colors

A monochrome ink ladder on true black, with one warm yellow that carries meaning rather than decoration.

### Primary
- **Lamp Oil Yellow** (oil): Tonight's oil line, the filled part of each week bar, the lit lantern glass and tank in the menu bar and app icon. It means oil and nothing else.

### Neutral
- **Midnight Black** (ground): The panel ground, the app icon tile, the lantern frame on light menu bars, the flame silhouette inside lit glass, and text on white-filled selected controls.
- **Empty Tank** (track): The unfilled part of the oil line and week bars; oil that has burned.
- **Hairline** (hairline): Divider rules between sections and the 1pt panel border.
- **Lifted Black** (raised): Hover fill for segments, the switch track, stepper circles and the Quit row.
- **Spent Grey** (off): Disabled stepper outline and chevron at the end of the bedtime range.
- **Control Outline** (outline): 1pt outlines of segmented control, stepper circles and switch track; dashed frames of unmeasured nights.
- **Ash Grey** (dim): Secondary text (detail line, figure units, week total, day labels, per-night values, shortcut hint) and the off switch knob.
- **Ink White** (ink): Primary text, the figure numerals, selected segment and on-switch fills, focus ring, and the lantern frame on dark menu bars.

### Named Rules
**The Oil Is the Only Colour Rule.** Yellow appears only where it shows oil or the oil's light. Never use it for buttons, selection, focus, links or emphasis.

**The White Means Chosen Rule.** A selected or on state fills with Ink White and flips its text to Midnight Black; there is no accent-coloured selection.

## Typography

**Display Font:** Inter (bundled Inter.ttf, variable wght axis; system font only as a load failure fallback)
**Body Font:** Inter
**Label/Mono Font:** Inter with tabular numerals (kNumberSpacingType, monospaced numbers)

**Character:** One family at four weights. A thin, tightly kerned display figure carries the number; medium weight carries the few headings and values; regular carries everything else.

### Hierarchy
- **Display** (300, 64pt, -0.04em kerning, tabular): The oil-left figure ("1h 13m") or "Empty". One per panel.
- **Display unit** (400, 0.3 x display = 19.2pt, Ash Grey): The "h" and "m" units beside the figure, separated by two spaces between parts.
- **Headline** (500, 15pt): The line under the figure ("of oil left tonight", "Time for bed.").
- **Title** (500, 13pt): Section heading ("Last seven nights").
- **Body** (400, 13.5pt): Settings row labels and the Quit row.
- **Body value** (500, 13.5pt, tabular): The bedtime value in the stepper.
- **Detail** (400, 12.5pt, Ash Grey): The one explanatory line under the headline; wraps within the 276pt text column, at most two lines.
- **Label** (500, 12.5pt, tabular): Segment labels and the menu bar title ("1h 13m left").
- **Caption** (400, 12pt, Ash Grey): Week total and the shortcut hint.
- **Day** (400, 11pt; 600 and Ink White for tonight): Weekday labels under bars.
- **Day value** (400, 10.5pt, tabular; "dry" at 600 in Ink White): Oil left per night in compact form ("1h35").

### Named Rules
**The Tabular Numbers Rule.** Every duration, time and count is set with tabular numerals so figures do not shift as the oil burns.

**The Light Figure Rule.** The largest type is the lightest weight (300). Emphasis below it comes from size and Ink White, never from bold.

## Layout

A fixed 320 x 486pt panel opened under the menu bar item, horizontally centred on it and kept 8pt inside the screen edge, 6pt below the bar. A 22pt gutter on both sides gives a 276pt content column. The top 180pt is the reservoir: figure at 18pt, headline at 98pt, detail at 120pt, then the oil line 14pt below the detail text, so it follows the text it belongs to. The week section starts 20pt below the reservoir; seven equal columns divide the content width, each holding an 8pt bar centred above its day label (8pt below) and value (23pt below). A hairline closes the week section, then settings rows sit on a 36pt rhythm with controls right-aligned to the gutter, then a hairline and the Quit row. Spacing values in use: 8, 14, 22 and 36pt.

## Elevation & Depth

Flat. The panel has no internal shadows or layering; structure comes from hairlines, outlines and the Lifted Black hover fill. The only shadows are platform ones: the borderless panel uses the system window shadow, and the app icon tile carries the macOS icon drop shadow (offset 1.2% of size downward, blur 2.5%, black at 30%).

### Named Rules
**The Flat Panel Rule.** Inside the panel nothing casts a shadow and nothing has a gradient. Depth is a 1pt line or a fill, never a blur.

## Shapes

Rounded ends and soft rectangles. Oil marks are full-radius capsules (2pt radius on the 4pt line, 4pt on 8pt bars). Controls use 6pt corners (segmented box, Quit hover) or full pills (switch track, stepper circles). The panel window uses a 12pt continuous corner with a 1pt Hairline border. Outlines are 1pt (1.2pt on the switch); chevrons and the focus ring are 1.5pt with round caps and joins. Unmeasured nights are a dashed outline (2 on, 2.5 off) in Control Outline, never a filled bar. The lantern is drawn on a 20 x 22 grid with a 1.3 unit stroke, round-capped guards and a rounded tank (2.2 radius).

## Components

### Oil Line (signature)
- **Character:** The one yellow line; tonight in a single stroke.
- **Shape:** Full content width, 4pt tall, 2pt radius.
- **Color:** Empty Tank track, Lamp Oil Yellow fill from the left to the fraction of oil left. Absent fill when out of oil.

### Week Bars (signature)
- **Character:** Seven capsules, each filled from the bottom to the oil that night had left.
- **Shape:** 8 x 46pt, 4pt radius.
- **Color:** Empty Tank track with Lamp Oil Yellow fill. A dry night shows track only, with "dry" in 600 Ink White. Nights before install show a dashed Control Outline frame and no value, so they never read as good nights.

### Segmented Control (Lamp holds)
- **Shape:** 6pt corners, 42 x 26pt segments, 1pt Control Outline border and 1pt dividers.
- **Selected:** Ink White fill, Midnight Black label.
- **Hover:** Lifted Black fill.

### Stepper (Bedtime)
- **Shape:** Two 24pt outlined circles flanking an 88pt tabular value.
- **Default:** 1pt Control Outline circle, 1.5pt Ink White chevron.
- **Hover:** Lifted Black fill. **Disabled:** circle and chevron in Spent Grey.

### Switch (Open at login)
- **Shape:** 40 x 22pt pill, 1.2pt stroke, 16pt knob inset 3pt.
- **Off:** Control Outline stroke, Ash Grey knob on the left; hover fills Lifted Black.
- **On:** Ink White track, Midnight Black knob on the right.

### Row Button (Quit)
- **Shape:** Full-width row, 30pt tall, 6pt corners, no resting fill.
- **Hover:** Lifted Black fill. Label left in Body, shortcut hint right in Caption Ash Grey.

### Focus Ring
- 1.5pt Ink White stroke, offset 4pt outside the control and following its shape (pill for stepper and switch, 10pt corners around the segmented box, 6pt and no offset on the Quit row). Shown only after keyboard navigation.

### Lantern (menu bar and app icon)
- Flat hurricane lantern. Frame in Midnight Black on light menu bars and Ink White on dark ones; glass and tank fill Lamp Oil Yellow with tonight's oil, the flame a Midnight Black silhouette inside the lit glass. Unlit shows a bare wick. The app icon is the dark-bar lantern on a Midnight Black rounded tile (18% corner radius).

## Do's and Don'ts

### Do:
- **Do** keep the ground true black (#000000) and set all text in bundled Inter.
- **Do** use Lamp Oil Yellow only for oil: the oil line, bar fills, and the lantern's glass and tank.
- **Do** fill selected and on states with Ink White and flip their text to Midnight Black.
- **Do** set every number with tabular numerals.
- **Do** draw unmeasured history as a dashed Control Outline frame, never as a full or empty bar.
- **Do** separate sections with 1pt Hairline rules inside the 22pt gutter.

### Don't:
- **Don't** use gradients anywhere, including the lantern and app icon.
- **Don't** use yellow for selection, focus, hover, links or emphasis.
- **Don't** add shadows inside the panel; the window shadow and app icon shadow are the only ones.
- **Don't** use a weight heavier than 600 or make the figure bold.
- **Don't** add illustration or franchise imagery beyond the flat lantern.
