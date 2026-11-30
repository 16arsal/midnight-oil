---
version: 1
slug: "main-swift"
primary_target: "main.swift"
related_targets: []
---

# Midnight Oil: menu bar icon and panel

Mode: Operate. Build path: code-led.

Audience: a public-release user, late at night in a dim room, glancing at the menu bar. Job: see how much oil is left tonight, see how the week went, change bedtime or lamp size. States: burning, past bedtime and idle, out of oil, daytime, first run (no history), nights before install. Constraints: one Swift file plus bundled Inter, AppKit, flat drawing, no gradients.

Chosen direction: pure black minimal, pinned by the user ("pure black minimalistic with only yellow for oil and font should be inter"). Memorable moment: the only colour on screen is the oil, so a glance at how much yellow is left answers the question.

Unresolved: Developer ID signing for distribution.

## Direction contract

THESIS: A black panel where the only colour is the oil: one large figure for the oil left tonight, one yellow line, seven yellow bars. It refuses the category default (grey system menu with an accent-coloured progress bar), ornament, illustration and gradients.

OWN-WORLD: Ground #000000. Ink #FFFFFF, secondary #8C8C8C, control outlines #6E6E6E, hairlines #262626, empty oil track #1C1C1C, hover #2A2A2A, disabled #3A3A3A. Yellow #F5C54A means oil and nothing else. Inter throughout: 64pt light figure with small grey units, 15pt medium line, 12.5 to 13.5pt text, tabular numerals. Selected and on states fill white.

STORY: One glance says how much oil is left tonight; a second says how the week went; then the user adjusts bedtime or lamp size and leaves.

FIRST VIEWPORT: 320pt panel. Top: the figure ("1h 13m") at 64pt, "of oil left tonight", one grey detail line, then a full-width 4pt yellow oil line. Below: "Last seven nights" with the week total, seven 8pt bars filled yellow to each night's oil left, dashed before install; then Bedtime stepper, Lamp holds segmented control, Open at login switch, Quit.

FORM: pure black minimal, pinned by the user's words. seed: none (direction pinned by the user; no roll was run)

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
