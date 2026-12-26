"""Offline design model, no network, no live game state. Python 3.10+."""
from dataclasses import dataclass
from fractions import Fraction as F
from math import ceil
from random import Random
from collections import Counter

SEED = 102237113296729
ODDS = (15, 20, 30, 50, 100)
# (boat speed, preferred route length, time spent diving, absolute stamp gate)
ROUTES = [(12, 180, 72, 0), (18, 360, 95, 2), (24, 600, 110, 6),
          (30, 900, 130, 12), (36, 1260, 145, 20)]


@dataclass(frozen=True)
class Log:
    settled: int = 0
    misses: int = 0
    pearls: int = 0
    shell_pieces: int = 0


def settle(old, serial, qualified, roll):
    # Oracle for a confirmed second reef task. RNG is supplied by caller.
    if serial <= old.settled or not qualified:
        return old
    if serial != old.settled + 1 or not 0 <= roll < 100:
        raise ValueError("invalid survey or roll")
    hit = roll < ODDS[old.misses]
    return Log(serial, 0 if hit else old.misses + 1,
               old.pearls + int(hit), old.shell_pieces + 1)


def law():
    survival = F(1)
    probabilities = []
    for p in ODDS:
        probabilities.append(survival * F(p, 100))
        survival *= 1 - F(p, 100)
    assert sum(probabilities) == 1
    return probabilities


def percentile(hist, ratio):
    need = ceil(sum(hist.values()) * ratio)
    for n in sorted(hist):
        need -= hist[n]
        if need <= 0:
            return n


def compare(n=100_000):
    probabilities = law()
    mean = sum((i+1)*v for i,v in enumerate(probabilities))
    flat = float(1 / mean)
    print("first-hit %", [round(float(v)*100, 3) for v in probabilities])
    print("mean", float(mean), "flat", round(flat, 6))
    print("flat miss 5/10", [(1-flat)**k for k in (5, 10)])
    for kind in ("flat", "guard"):
        rng = Random(SEED)
        hist = Counter()
        for _ in range(n):
            count = 1
            while rng.random() >= (flat if kind=="flat" else ODDS[count-1]/100):
                count += 1
            hist[count] += 1
        avg = sum(k*v for k,v in hist.items())/n
        print(kind, "avg",avg,"p50/p90/p95/p99",
              [percentile(hist,p) for p in (.5,.9,.95,.99)],
              "over5",sum(v for k,v in hist.items() if k>5))
        assert abs(avg-float(mean)) < .04
        if kind == "guard":
            assert max(hist) <= 5
    # Independent trial completion, 120s starts, every attempt costs same time.
    for clear in (.55, .8, 1.0):
        rng = Random(SEED)
        hist = Counter()
        for _ in range(n):
            done = attempts = 0
            while True:
                attempts += 1
                if rng.random() >= clear:
                    continue
                if rng.randrange(100) < ODDS[done]:
                    break
                done += 1
            hist[attempts] += 1
        print("clear", clear,"avg minutes",round(2*float(mean)/clear,2),
              "p90 minutes",2*percentile(hist,.90))


def check():
    s = Log()
    for i in range(1,6):
        assert settle(s,i,False,0)==s
        s = settle(s,i,True,99)
        assert settle(s,i,True,0)==s
        assert s.shell_pieces==i and s.pearls==int(i==5)
    assert s.misses==0
    for misses,p in enumerate(ODDS):
        assert sum(settle(Log(misses=misses),1,True,x).pearls
                   for x in range(100)) == p
    for speed, length, dive, gate in ROUTES:
        print("gate",gate,"seconds",2*length/speed+dive+18)
    totals = [0]
    for i, (speed, length, dive, gate) in enumerate(ROUTES[:-1]):
        count = ROUTES[i+1][-1] - gate
        totals.append(totals[-1] + count*(2*length/speed+dive+18))
    assert totals == [0, 240, 852, 1920, 3584]
    assert max(2*l/v+t+18 for v,l,t,_ in ROUTES) < 300
    assert [2*n for n in (1,4,8)] == [2,8,16]


if __name__ == "__main__":
    check()
    compare()
