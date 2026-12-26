# Cinematic Menu Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Deliver the approved cinematic, text-led game menus.
**Architecture:** Shared transparent text controls and full-screen presentation in menu.gd; a small custom Control draws selection slashes/underlines. Screen builders separate the home, difficulty, and utility layouts. runner.gd renders only the skyline behind non-gameplay menus.
**Tech Stack:** Existing Godot 4 / GDScript and bundled assets.
**Spec:** docs/superpowers/specs/2026-11-10-cinematic-menu-design.md

## Global Constraints
- Retain gameplay, settings, records, credits, and return paths.
- Existing scalable 1280×720 viewport; no dependencies or downloaded artwork.
- Reduced Motion disables decorative animation.

## Review Focus
- Keyboard navigation follows reading order and wraps predictably.
- Hover, keyboard focus, and disabled controls remain distinct.
- Long challenge names and records fit their regions.
- Settings/profile return to their originating paused run.
- Pause/results remain legible against the frozen scene.

## Task 1: Shared presentation and home
- [x] Add custom text control drawing and shared palette/layout helpers.
- [x] Replace the main menu with a left navigation list and right runner/records composition.
- [x] Render only skyline behind non-gameplay menus; use gradient shading.

## Task 2: Remaining screens
- [x] Use consistent full-screen margins, typography, separators, and text controls for difficulty, settings, credits, profile, pause, and results.
- [x] Preserve button action prefixes used by existing integration tests; explicitly link focus in reading order.
- [x] Keep reduced motion and immediate focus feedback.

## Task 3: Verify
- [x] Run scripts/test-game.ps1 (all suites).
- [x] Capture main, difficulty, settings, credits, profile, pause, and results with actual renderer; inspect text fit and focus.
- [x] Review modified files for navigation regressions; document final changes.

This is a reversible visual redesign; use existing behavioral tests and actual-renderer visual checks rather than tests duplicating styling details.

## Completion record
- All ten suites passed without runtime/script errors, including real keyboard-input navigation checks.
- Inspected renderer captures of main, difficulty, settings, credits, equipped/locked profile, pause, and results.
- Independent review found initial profile focus should follow the equipped style; corrected and verified by menu_navigation.gd.
- Work completed in the supplied project directory; it contains no Git repository, so no branch or commit was created.
