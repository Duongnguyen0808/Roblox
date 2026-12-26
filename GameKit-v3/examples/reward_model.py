"""Offline teaching fixture. No network, persistence, platform APIs or real rewards."""
from dataclasses import dataclass, replace


@dataclass(frozen=True)
class Profile:
    owner: str
    balance: int
    grants: tuple[tuple[str, str, int], ...] = ()


def apply_verified_event(profile, owner, event_id, amount):
    # The caller supplies a previously verified event in this fictional store.
    if profile is None or profile.owner != owner:
        raise ValueError("No active record for this owner")
    if not isinstance(event_id, str) or not event_id or type(amount) is not int or amount <= 0:
        raise ValueError("Invalid fixture")
    event = (event_id, owner, amount)
    for previous in profile.grants:
        if previous[0] == event_id:
            if previous != event:
                raise ValueError("Mismatched replay")
            return profile
    return replace(profile, balance=profile.balance + amount, grants=profile.grants + (event,))


def exercise():
    baseline = Profile("test-player", 10)
    event = ("test-player", "R", 3)
    candidate = apply_verified_event(baseline, *event)
    # Simulate an interrupted write by discarding the candidate.
    committed = apply_verified_event(baseline, *event)
    # Simulate a lost acknowledgement by replaying on the committed version.
    replayed = apply_verified_event(committed, *event)
    if candidate != committed or committed != replayed or replayed.balance != 13:
        raise AssertionError("Retry changed outcome")
    for record, request in [(None, event), (baseline, ("other", "R", 3)),
                            (committed, ("test-player", "R", 4))]:
        try:
            apply_verified_event(record, *request)
        except ValueError:
            continue
        raise AssertionError("Unexpected acceptance")
    print("PASS | one grant, balance 13. Atomic storage and concurrency remain untested.")


if __name__ == "__main__":
    exercise()
