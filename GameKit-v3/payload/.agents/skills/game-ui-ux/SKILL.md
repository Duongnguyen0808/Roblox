---
name: game-ui-ux
description: "Build responsive menus, HUDs and input flows. Use for HUD, inventory, dialog, localization, controller focus or touch layout problems."
---

# Build one complete interaction

1. Identify the primary player decision, the most important world information that must stay visible, supported inputs, language and smallest viewport. Trace one real data source and one action handler. Capture normal and failing states with identical scale. Keep player-facing strings in the existing localization system.
2. Sketch a hierarchy in grayscale. Put the current goal and one primary action first. Separate persistent HUD, dismissible panels and transient feedback. Reserve a stable close action. Change whitespace, emphasis or density before layering gradients and strokes. Use the project's type, icon, spacing and contrast tokens. Verify glyphs and color-independent cues.
3. Define the full action cycle. Bind input once. Show pending while a request is outstanding. Ignore stale results after close or selection change. Make retries explicit and preserve the selection on failure. Keep authoritative transactions outside the view.
4. Size from the safe rectangle. Clamp the panel to available width and height. Switch to a single column when the minimum column widths and gap no longer fit. Pin critical actions outside the scrolling area. Wrap prose, reserve space for numerals and support text scaling. Restore focus on dismiss. Keep gameplay input from firing through the panel.
5. On Roblox check ScreenGui.ScreenInsets, AnchorPoint, layout ownership, AutomaticSize, ScrollingFrame, UISizeConstraint and UITextSizeConstraint together. A size constraint can override a layout. Use GuiButton.Activated for supported activation paths. Inspect runtime PlayerGui and edit its actual source. Reuse existing React Luau, Fusion or native UI patterns.
6. Check the longest real translation plus an expanded test string, keyboard, touch and controller as supported. Open, scroll, cancel, reopen, rotate or resize while pending. Capture before/after at the same viewport. Record clipping and tap outcomes separately from design opinions.

Use `gamekit/templates/VISUAL.md` when a reference is supplied. For an inventory recipe, open `gamekit/recipes/INVENTORY.md`.
