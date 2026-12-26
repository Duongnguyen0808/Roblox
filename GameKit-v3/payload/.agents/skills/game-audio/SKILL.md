---
name: game-audio
description: "Mix game sound effects, spatial cues and ambience. Use for sound cue timing, distance falloff, looping ambience, ducking and accessibility."
---

# Verify a cue in the mix

Map the listener, event and owner. Preserve the existing bus layout and player settings. Use only permitted audio. Record source, author, reuse rights and any attribution. Do not assume a marketplace preview grants use in another engine.

- Give confirmation, danger, movement, UI and ambience separate priorities. Start with a dry cue in the actual mix. Compare against dialogue and other essential sounds at normal volume. Set concurrency and cooldown per source where repetition masks gameplay.
- Attach diegetic one-shots to the right world position. Keep local interface feedback local. Match contact to authorized markers and suppress duplicates after server reconciliation. Test near, far, occluded and off-camera listeners.
- Fade loops on state changes. Stop and release them on scene unload, cancellation and respawn. Check pooled objects for an old emitter or a retained playback position. Respect independent volume controls and mute.
- Pair critical sound-only information with a readable visual or optional haptic cue. Check headphones, a phone speaker, mono and muted play where available. Compare repeated triggers, scene re-entry and missing asset fallback. Report what was actually heard and measured.
