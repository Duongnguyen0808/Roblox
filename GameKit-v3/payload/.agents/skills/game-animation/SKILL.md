---
name: game-animation
description: "Fix motion timing, rig playback, props and camera transitions. Use for keyframes, tween cancellation, rig motion, animation markers and camera feel."
---

# Build an interruptible motion

1. Identify the owner of each channel. Split authoritative state from visible interpolation. Check skeleton and rig type, local axes, pivot, root movement, priority, blending, constraints, asset permission, network visibility and camera owner.
2. Block poses at anticipation, contact, overshoot and settle. Compare silhouette at gameplay zoom. Use a marker for contact when possible. Confirm timing at slowed and normal playback. Foot slides usually need a contact or root-speed check before another ease curve.
3. Pick a time-bound tween when the endpoint time matters. For a moving target try a damped spring already present in the project. Keep physics and interpolation clocks separate. Do not make gameplay outcomes depend on animation playback, dropped frames or a marker arriving from a client.
4. On interrupt, sample the current pose, invalidate the previous completion token, stop the prior track or tween and retarget from the sampled pose. Only the current generation may restore controls or finalize a visual state. Define behavior on unload, respawn, destroyed target and reduced motion. Restore camera type, field of view and input state only when still the owner.
5. On Roblox resolve the existing replicated Animator, reuse tracks for the rig lifetime and check animation permissions. Bind AnimationTrack:GetMarkerReachedSignal to named events and disconnect on teardown. For a model door, interpolate a supported value and apply the intended pivot through the project mechanism. Confirm collision and late-join state separately.
6. Test rapid reversal at 10%, 50% and 90% of the motion, repeat ten cycles and cancel during a scene change. Check endpoint drift, jitter, duplicate audio, old callbacks and camera ownership. Supply a short clip or an explicit motion verification gap.

Example door: one logical closed pivot, one open pivot. Compute each pose from the same pair. Reversing halfway should cover only the remaining distance. A completion from the canceled opening must never re-open the door.
