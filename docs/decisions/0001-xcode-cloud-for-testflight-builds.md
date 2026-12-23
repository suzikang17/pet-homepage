---
date: 2026-12-23
title: "Build TestFlight releases on Xcode Cloud"
category: Tooling
revisit: true
---

# Build TestFlight releases on Xcode Cloud

## Why this choice

On 2026-12-23 GitHub was short of macOS runners. It dropped two of our jobs, including a TestFlight build, after about 15 minutes in the queue without starting them. Xcode Cloud builds on Apple's Macs, manages signing itself, and is included in the developer membership (25 compute hours a month).

## Options considered

1. **Xcode Cloud** (chosen)
2. **GitHub Actions**: works and is free for this public repo, but depends on macOS runner capacity and needs App Store Connect keys and unsigned-archive workarounds.
3. **Expo EAS Build**: made for Expo and React Native; this app is native Swift.

## Tradeoffs

- The workflow is configured in Xcode or App Store Connect, not in this repo.
- The Xcode project stays generated and uncommitted. `ios/ci_scripts/ci_post_clone.sh` creates it on each build. If Xcode Cloud will not accept that, commit the generated project.
- Xcode Cloud numbers builds from 1, which would collide with the existing 1.0 builds, so the app moves to version 1.1.
- Do not ship 1.1 from both services: GitHub's run numbers and Xcode Cloud's build numbers are separate counts.

## Status

The repo side is ready; the workflow still has to be created in Xcode. Keep the GitHub TestFlight workflow as a fallback until an Xcode Cloud build reaches TestFlight, then remove it.
