# Inventory panel experiment

**Question** Can a player inspect an item and exit without losing their place in the list?

Use the existing theme. A first prototype can start with 12 units of padding, an 8-unit gap and an 88-unit minimum card. Treat these as local layout units and calibrate on a real phone.

1. Reserve the top row for a wrapping title plus a fixed dismiss control. Give the remaining height to the scroll area. Keep the selected-item action visible above the bottom inset.
2. Compute columns from measured inner width W after subtracting padding and any sidebar. Use `max(1, floor((W + gap) / (cardMin + gap)))`. Distribute leftover width evenly. If W is smaller than one card, use a compact list. For W = 300, gap = 8 and cardMin = 88, three cards take about 94.7 units each.
3. When a detail pane will not fit, open a secondary view. Retain the selected ID and scroll anchor. On return, focus the next valid item if the selected one vanished. Avoid resetting scroll when only a count changes.
4. Bind rows by stable item IDs. On recycling, clear the old icon, pending request and callback. Discard late thumbnail responses if the row's ID changed.

| Fixture | Observable result |
|---|---|
| Empty and loading | Distinct states. Close works in both. |
| One extremely long label | No overlap with count or close action. |
| 100 entries with rapid scrolling | No wrong thumbnails or duplicate activation. |
| Double activation then timeout | At most one pending transaction. Retry reconciles state. |
| Controller back after item deletion | Focus lands on a visible control. |

Use dummy data in an isolated view. Never bind a visual test to a real purchase.
