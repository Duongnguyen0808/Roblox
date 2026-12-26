---
name: game-data
description: "Handle saves, migrations, inventory and purchase retries. Use for save corruption, schema upgrades, inventory consistency and reward deduplication."
---

# Protect player progress

- Map record ownership, key scope, schema, defaults, save cadence, session lifetime and error policy. Separate a confirmed new record from an unavailable read. Never replace an uncertain load with defaults. Test with fixtures in an isolated namespace. Preserve unknown fields for forward compatibility.
- Write a versioned migration with explicit preconditions. Keep a representative old record and expected result. Apply twice, check invariants, refuse unknown future versions and document the reverse path or restore point. Test empty, corrupted, partial and interrupted saves.
- Bind a transaction to a stable identity and verified recipient. Commit the entitlement and deduplication evidence together when storage supports it. On a retry return the durable outcome. Across independent records, use the project's reconciliation mechanism and model partial failure explicitly. A local in-memory flag will disappear after a restart.
- On Roblox use a separate test experience for any Studio service tests. Protect fallible calls, make retries bounded and budget-aware, and keep UpdateAsync transforms side-effect free, non-yielding and safe to repeat. Keep writes under a single owner if a session manager already exists. Stop mutations after session loss. Do not mix direct writes with a profile library on the same keys.
- Distinguish developer products from passes. For developer products trace the existing server ProcessReceipt handler. Keep one routing owner. A purchase prompt closing cannot prove delivery. Acknowledge only durable grants or an already verified grant, and keep unresolved receipts retryable per current platform documentation. Do not initiate real purchases in tests.

Use `gamekit/recipes/SAVE-RETRY.md` to exercise crash windows. Report remaining risks including concurrency and recovery. If the storage layer cannot prove a property, state which guarantee is missing.
