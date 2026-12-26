---
name: game-vfx
description: "Tune particle bursts, trails and combat readability. Use for particles, flipbooks, reward reveals, action cues or effects that obscure play."
---

# Time the cue before decorating it

- Name what the viewer must infer, the trigger, world or screen space, camera distance, target surface and simultaneous count. Identify the rule that owns the event. Make an annotated before clip if possible.
- Prototype the readable shape first. Separate anticipation, contact and decay. Give each layer a single job. Map size, transparency, hue and direction over normalized lifetime. Lock the contact frame to a real event. Remove any layer that hides an important target. Never convey a critical warning through color alone.
- Choose an emitter for a burst, trail for a moving path, beam for linked points, mesh for a controlled silhouette or flipbook for authored shape evolution. Check sprite padding, alpha edges and blending against bright and dark backgrounds.
- For Roblox, place an Attachment in a confirmed frame. For one-shot ParticleEmitter bursts, disable continuous emission and call Emit(count) once. Stop generation on cancellation, then allow active particles to expire or clear them on a deliberate reset. Check for stale trail segments after teleport. Reset pooled attachments, transforms, timing and listeners before reuse.
- Keep outcomes authoritative. Deduplicate predicted and confirmed cosmetic events by action ID where applicable. Reclaim objects on completion, cancellation, scene unload and target loss. Keep a critical cue in low quality and reduced-motion modes.
- Measure repeated bursts from gameplay distance. Compare transparent screen coverage, overlapping layers, frame spikes and retained instance count after decay. Test the worst overlap before adding pooling. Return an annotated timeline, clip or explicitly untested motion, measured cost and fallback.

See `gamekit/recipes/IMPACT.md` for a concrete timing pass.
