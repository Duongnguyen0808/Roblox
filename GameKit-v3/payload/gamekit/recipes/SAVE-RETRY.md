# Reward retry exercise

Start each case with a synthetic record of 10 tokens. A verified event R adds 3. Treat the balance and grant history as a single record for this exercise. Keep fixture history for all tests. Production retention needs a separate design.

| Failure point | Expected durable state | Recovery |
|---|---|---|
| Load failed | Unknown | Stop writes and retry the read safely |
| Before commit | 10 with R absent | Replay R once |
| Commit succeeded but reply was lost | 13 with R recorded | Read durable result and confirm without another grant |
| Concurrent duplicate R | 13 with one R | Serialize or use a conflicting-write retry that rechecks R |
| R reused with different payload | Original record unchanged | Reject and investigate |
| Session lost while pending | No stale-owner mutation | Reconcile from the active owner |

A passing path consists of verified event, ownership check, pure state transform, confirmed durable write and acknowledgment. Test cross-record operations separately. If an operation writes two independent stores, a single-record test cannot establish atomicity.

A runnable standard-library example is in the distribution under `examples/reward_model.py`. It checks pure state transitions using fictional data. It cannot verify storage, networking or real purchase handling.
