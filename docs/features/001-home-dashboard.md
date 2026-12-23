---
lore_type: feature
title: "Home dashboard"
status: shipped
area: ios
entry_point: "Home tab"
since: 2026-06-27
---

**One glance answers "how is my pet doing and what's coming up?"**

## How it works
Home opens on the active pet's card (today's photo and the pet's name), followed by **Recent moments** (latest photos), **Care routine** (a tile per recurring dose or activity), **Upcoming reminders** (everything dated, most urgent first) and **Recent activity** (the last few logged records). The gear opens Settings.

## Details
- Tap a care tile to open its history and log form; hold it to log immediately, with an Undo strip.
- The camera button on the pet card opens the pet menu: switch pet, add pet, change photo (see Multi-pet).
- "See all" on Recent moments opens the Gallery tab.

## Design notes
- Home is deliberately read-mostly: capture happens via the center camera tab and Timeline's "+" (a bottom capture bar was tried and removed as a third redundant entry point).
- Home uses the NoteBook app's visual style (`DesignSystem/NotebookStyle.swift`); the other tabs still use `Theme`.
