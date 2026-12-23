---
lore_type: devlog
created: 2026-12-23
title: "Home reskinned in the NoteBook look"
date: 2026-12-23
day: 53
---

**Home now uses the visual style of the NoteBook app (white paper, ink outlines, DM Sans); every other screen is unchanged.**

## What got done

- Added `NotebookStyle.swift`: tokens, bundled DM Sans, outline and hard-shadow modifiers, page header, section label, flat row and due badge.
- Replaced Home's rounded hero banner with a plain header (title, date, rule) and an outlined `PetHeroCard` holding the daily photo and pet name.
- Restyled the Care routine tiles, Recent moments strip and Undo strip; Upcoming reminders and Recent activity became flat hairline rows.
- Removed `BrandScreen`, whose only caller was Home.
- Added a unit test that the DM Sans faces register from the bundle.

## Decisions

- **Separate `Notebook` tokens instead of editing `Theme`.** Only Home was meant to change, and `Theme` feeds every screen.
- **NoteBook's neutrals, this app's yellow.** NoteBook's own accents are green and blue; yellow is this app's identity and matches the icon.
- **Hard shadow on the pet card only.** NoteBook keeps it for a screen's few heavy elements.
- **Home has its own reminder row.** `UpcomingReminderRow` is still used by Schedule. Both read `DueState`, so wording and dates cannot drift, only styling.

## Issues

- The iOS suite passed on its third CI attempt. Attempt 1 hit the known Core Data nil-insert flake. Attempt 2 failed `testSecondActivitySaveCancelsPriorReminder` with `NSCocoaErrorDomain` 1560; that looks related but is unconfirmed.
- The first UI test run timed out launching the app on a cold simulator.

## What to remember

- `Font.dm` falls back to the system font silently, so the font test is what catches a missing file.
- `Theme.primaryDeep` is a fixed amber and is hard to read on charcoal. `Notebook.accentInk` switches to yellow in dark mode.

---

## Commits

- c993161 feat(ios): reskin Home in the NoteBook look
