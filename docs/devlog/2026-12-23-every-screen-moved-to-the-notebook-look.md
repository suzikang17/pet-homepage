---
lore_type: devlog
created: 2026-12-23
title: "Every screen moved to the NoteBook look"
date: 2026-12-23
day: 54
---

**Schedule, Gallery, Care Team, Settings and every sheet and form now share Home's NoteBook look; the old `Theme` design system is gone.**

## What got done

- Extended `NotebookStyle.swift` with the shared pieces the other screens needed: card, pill button, chip, flat list section, empty state, header buttons, and `NotebookAppearance` for the UIKit-backed bars and segmented controls.
- Replaced the gradient banner on each tab with the plain ruled page header.
- Turned grouped forms into flat lists with hairlines. Sheet headers are ink text on the page instead of white on yellow.
- Log icons are all yellow instead of one colour per record type.
- Restyled the lock-screen walk timer in the app's yellow.
- Shipped as TestFlight build 81 (version 1.1), built on GitHub's `macos-15-intel` runner after the `macos-15` queue dropped the job twice.
- Deleted `Theme.swift`, `HeroHeader` and the `Brand*` components.

## Decisions

- **Replace `Theme` instead of repointing it.** Two names for one look would let screens drift apart again.
- **`List`, not `Form`.** The flat look needs the plain list style, and `Form` keeps its grouped boxes.
- **Disabled buttons are flat.** A hard shadow shows through a faded fill and looks muddy.
- **Capture's photo and tag chips stay on the page margin.** Edge to edge, two UI tests could no longer tap the off-screen chips.

## Issues

- Three UI tests also fail on `main` from before this change: `testCapturedRecordAppearsInBothGalleryAndLog`, `testPhotoCellOpensFullScreenViewer` and `testScheduleSeedAndCheckOffWithPhoto`. The regular CI only runs unit tests, so nobody saw them.
- The Schedule one fails because `scheduleRow.<name>` on the row replaces the checkbox's own `scheduleCheck.<name>`. The checkbox's accessibility label is also just "circle". The Gallery cause is unknown.
- In dark mode, plain form labels are system white, not the cream used elsewhere.

## What to remember

- `listRowInsets` on a `Section` loses to insets already set on its rows, and `NotebookSection` sets them.
- `XCUIDevice.shared.appearance = .dark` had no effect in CI; `xcrun simctl ui <udid> appearance dark` worked.

---

## Commits

- 03f687e feat(ios): move every screen to the NoteBook look
- 7ed24b0 fix(ios): flat disabled buttons and aligned list dividers
- fd5a9cf fix(ios): let the capture photo and tag chips run edge to edge
- 8bc46ca fix(ios): keep the capture photo and tag chips on the page margin
- 3c8d3ba ci: build TestFlight on GitHub's Intel Macs
