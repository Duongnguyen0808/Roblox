# One effect, three measurable passes

Example for a stylized water landing. All values are artistic starting points. Keep timing independent of display refresh rate. Use an original or licensed texture.

| Layer | Start / end | First pass | Cheap variant |
|---|---|---|---|
| Contact | 0 to 70 ms | Small bright shape at contact, quick fade | Retain |
| Ring | 0 to 480 ms | One thin ring oriented to surface normal, ease outward | Retain |
| Droplets | 10 to 380 ms | Six short arcs with varied heights | Two or zero |
| Mist | 45 to 300 ms | One soft patch behind the arcs | Omit |

**Silhouette pass.** Mute everything except the ring. At gameplay zoom, confirm the point of contact stays obvious on dark and light water. If the ring intersects geometry, fix the frame or clipping before adding opacity.

**Timing pass.** Scrub a 60 fps capture at frames 0, 3, 9 and 29 relative to the actual event. Verify one contact and a clean tail. Repeat at another frame rate and with two participants. If a duplicate appears, trace local prediction and server confirmation first.

**Stress pass.** Compare isolated and overlapping effects at the same camera. After the longest lifetime and cleanup delay, count active instances and listeners. For a low-tier fallback preserve direction and contact time. A large soft quad may cost more screen fill than several tiny droplets.
