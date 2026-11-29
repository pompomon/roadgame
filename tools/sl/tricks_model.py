"""The tricks' model (TRICKS_PLAN.md P8): slide_model.py's roads, with warps, mirages and decoy cars.

Each trick draws from a stream of its own, a fixed number of rolls a straight or a junction, as the
slides do (SLIDE_PLAN.md X11), so that a chance changes no other roll:
- a warp: 3 a sampled straight (whether, side, place). Its band of WARP_BAND path tiles keeps
  WARP_MARGIN straight tiles before it and after it, on a straight that doesn't slide;
- a mirage: 2 a junction (whether, length). At a decoy, on the turn's side, with no exits, it is
  claimed as a dead end is, so it can cut later dead ends and veto backward slides: the checks count
  both, and whether any of its cells was taken when it was laid;
- a decoy car: 3 a junction (whether, lie, which wrong exit), never at a mirage's junction.

"Problems" are slide_model.py's: overlaps, dropped or missing wrong exits, cut straight-on dead ends
and opposite-turn dead ends under 2 tiles (docs/ROADGEN.md R5).
"""

import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slide_model as m  # noqa: E402

WARP_BAND = 4
WARP_MARGIN = 1
DEAD_END_MIN = 6
DEAD_END_MAX = 9


class Gen(m.Gen):
    def __init__(self, seed, schedule, chances, back_share, tricks, veto=True, endless_area=None):
        super().__init__(random.Random(seed), schedule, chances, back_share, veto, endless_area)
        self.tricks = tricks
        self.warp_rng = random.Random("%d:warp" % seed)
        self.mirage_rng = random.Random("%d:mirage" % seed)
        self.car_rng = random.Random("%d:decoy_car" % seed)
        self.warps = 0
        self.warp_places = set()
        self.mirages = 0
        self.mirage_cells = 0
        self.mirage_taken = 0  # cells already taken when a mirage was laid
        self.mirage_cut_ends = 0  # later dead ends that a mirage cut short
        self.mirage_vetoes = 0  # backward slides that a mirage's cell vetoed
        self.cars = 0
        self.cars_lying = 0
        self.decoys = 0
        self.junctions = 0

    def sample(self):
        s = super().sample()
        self.warp_rolls = (self.warp_rng.random(), self.warp_rng.random(), self.warp_rng.random())
        return s

    def plan_straight(self, s):
        before = (list(self.slides), list(self.vetoed))
        tiles = super().plan_straight(s)
        slid = self.slides != before[0]
        if self.vetoed != before[1]:
            # The cells that the veto saw, as slide_model.py builds them.
            h = self.heading
            _roll, side_roll, pos_roll = self.rolls
            back = side_roll < self.back_share
            side = (m.E if h == m.N else m.S) if back else (m.W if h == m.N else m.N)
            p = m.MARGIN + int(pos_roll * (s - 2 * m.MARGIN - 1))
            c1 = m.add(self.cursor, h, p)
            c2 = m.add(c1, side)
            j = m.add(c2, h, s - p - 1)
            cells = [c1] + [m.add(c2, h, k) for k in range(0, s - p)]
            if back:
                cells += [m.add(j, side, 1), m.add(j, side, 2)]
            if any(self.occ.get(c) == "mirage" for c in cells):
                self.mirage_vetoes += 1
        if slid or not self.sampled or self.pit or self.finishing:
            return tiles
        if s < WARP_BAND + 2 * WARP_MARGIN:
            return tiles
        roll, _side_roll, place_roll = self.warp_rolls
        if roll >= self.tricks["warp"].get(self.area, 0.0):
            return tiles
        first = WARP_MARGIN + int(place_roll * (s - WARP_BAND - 2 * WARP_MARGIN + 1))
        assert WARP_MARGIN <= first and first + WARP_BAND <= s - WARP_MARGIN, (first, s)
        self.warps += 1
        self.warp_places.add((s, first))
        return tiles

    def free_run(self, cell, h, length):
        fits = super().free_run(cell, h, length)
        if fits < length and self.occ.get(m.add(cell, h, fits + 1)) == "mirage":
            self.mirage_cut_ends += 1
        return fits

    def junction(self):
        """slide_model.Gen.junction(), with the tricks' rolls after the road's."""
        a = m.AREAS[self.area]
        h = self.heading
        turn = m.turn_for(self.turns + self.parity, h)
        r = self.rng.random()
        kind = "T"
        if r < a["cross"]:
            kind = "X"
        elif r < a["cross"] + a["side"]:
            kind = "SIDE"
        elif r < a["cross"] + a["side"] + a["decoy"]:
            kind = "DECOY"
        cell = self.cursor
        self.claim(cell, "path")
        self.path.append(cell)
        wrong = []
        if kind != "SIDE":
            wrong.append(("opp", m.opp(turn)))
        if kind in ("X", "SIDE"):
            wrong.append(("on", h))
        exits = []
        for what, ex in wrong:
            length = self.rng.randint(DEAD_END_MIN, DEAD_END_MAX)
            fits = self.free_run(cell, ex, length)
            if fits == 0:
                self.dropped += 1
                continue
            if what == "opp" and fits < 2:
                self.short_opp += 1
            if what == "on" and fits < length:
                self.cut_straight_on += 1
            for k in range(1, fits + 1):
                self.claim(m.add(cell, ex, k), "dead")
            exits.append(ex)
        if not exits:
            self.no_wrong += 1
        self.junctions += 1
        # The tricks: a fixed number of rolls from each stream at every junction.
        mirage_roll, mirage_length = self.mirage_rng.random(), self.mirage_rng.randint(
            DEAD_END_MIN, DEAD_END_MAX)
        car_roll, lie_roll, pick_roll = (self.car_rng.random(), self.car_rng.random(),
                                         self.car_rng.random())
        mirage = False
        if kind == "DECOY":
            self.decoys += 1
            if mirage_roll < self.tricks["mirage"].get(self.area, 0.0):
                fits = 0
                for k in range(1, mirage_length + 1):
                    if m.add(cell, turn, k) in self.occ:
                        self.mirage_taken += 1
                        break
                    fits = k
                if fits >= 2:
                    mirage = True
                    self.mirages += 1
                    self.mirage_cells += fits
                    for k in range(1, fits + 1):
                        self.claim(m.add(cell, turn, k), "mirage")
        if not mirage and car_roll < self.tricks["car"].get(self.area, 0.0):
            self.cars += 1
            if lie_roll < self.tricks["lie"] and exits:
                self.cars_lying += 1
                _ = exits[int(pick_roll * len(exits))]
        out = h if kind == "DECOY" else turn
        self.cursor = m.add(cell, out)
        if kind == "DECOY":
            self.straight_left = self.sample()
            return
        self.heading = turn
        self.turns += 1
        entry = self.due()
        if entry is None:
            self.straight_left = self.sample()
        elif entry[2] > 0:
            self.pending = entry[1]
            self.set_left = entry[2]
            self.pit = entry[3]
        else:
            self.enter(entry[1])
            self.pit = entry[3]
        self.finishing = self.finish_due()


KEYS = ("overlaps", "dropped", "no_wrong", "short_opp", "cut_on", "fwd", "back", "vetoed_fwd",
        "vetoed_back", "warps", "mirages", "mirage_cells", "mirage_taken", "mirage_cut_ends",
        "mirage_vetoes", "cars", "cars_lying", "decoys", "junctions")


def run(schedule, seeds, chances, back_share, tricks, veto=True, endless_area=None, turns=300):
    totals = dict.fromkeys(KEYS, 0)
    totals["runs_with_problem"] = 0
    places = set()
    for seed in range(seeds):
        g = Gen(seed, schedule, chances, back_share, tricks, veto, endless_area)
        steps = 0
        while steps < 20000:
            steps += 1
            if g.next_tile() == "done" or (endless_area and g.turns >= turns):
                break
        got = dict(overlaps=g.overlaps, dropped=g.dropped, no_wrong=g.no_wrong,
                   short_opp=g.short_opp, cut_on=g.cut_straight_on, fwd=g.slides[0],
                   back=g.slides[1], vetoed_fwd=g.vetoed[0], vetoed_back=g.vetoed[1],
                   warps=g.warps, mirages=g.mirages, mirage_cells=g.mirage_cells,
                   mirage_taken=g.mirage_taken, mirage_cut_ends=g.mirage_cut_ends,
                   mirage_vetoes=g.mirage_vetoes, cars=g.cars, cars_lying=g.cars_lying,
                   decoys=g.decoys, junctions=g.junctions)
        problem = got["overlaps"] + got["dropped"] + got["no_wrong"] + got["short_opp"] + got[
            "cut_on"] + got["mirage_taken"]
        totals["runs_with_problem"] += 1 if problem else 0
        for k in KEYS:
            totals[k] += got[k]
        places |= g.warp_places
    totals["warp_places"] = len(places)
    return totals


def per_run(t, seeds):
    return ", ".join("%s %.2f" % (k, t[k] / seeds) for k in (
        "fwd", "back", "warps", "decoys", "mirages", "cars", "cars_lying", "junctions"))


def checks(t):
    return ", ".join("%s %d" % (k, t[k]) for k in (
        "overlaps", "dropped", "no_wrong", "short_opp", "cut_on", "mirage_taken",
        "runs_with_problem", "mirage_cut_ends", "mirage_vetoes", "vetoed_back"))


Q5 = {"rural": 0.15, "meadows": 0.2, "village": 0.2, "desert": 0.25}
DEFAULTS = {
    "warp": {"rural": 0.1, "meadows": 0.1, "village": 0.1, "desert": 0.15},
    "mirage": {"desert": 0.5},
    "car": {a: 0.1 for a in ("rural", "meadows", "village", "desert")},
    "lie": 0.5,
}
EVERY = {
    "warp": {a: 1.0 for a in m.AREAS},
    "mirage": {a: 1.0 for a in m.AREAS},
    "car": {a: 1.0 for a in m.AREAS},
    "lie": 1.0,
}
ALL = {a: 1.0 for a in m.AREAS}


if __name__ == "__main__":
    seeds = int(sys.argv[1]) if len(sys.argv) > 1 else 1000
    for name, sched in (("pier", m.PIER), ("home", m.HOME)):
        t = run(sched, seeds, Q5, 0.5, DEFAULTS)
        print(name, "defaults (Q5, Q10)     |", per_run(t, seeds), "|", checks(t))
    for name, sched in (("pier", m.PIER), ("home", m.HOME)):
        for label, slides, share, veto in (("every trick, Q5 slides", Q5, 0.5, True),
                                           ("every trick, every slide back", ALL, 1.0, True),
                                           ("every trick, no slides", {}, 0.5, True)):
            t = run(sched, seeds, slides, share, EVERY, veto)
            print(name, label, "|", per_run(t, seeds), "|", checks(t))
    wide = dict(lo=2, hi=12, cross=0.3, side=0.2, decoy=0.15)
    m.AREAS["wide"] = wide
    every = dict(EVERY, warp={a: 1.0 for a in m.AREAS}, mirage={a: 1.0 for a in m.AREAS},
                 car={a: 1.0 for a in m.AREAS})
    allw = {a: 1.0 for a in m.AREAS}
    for area in ("rural", "village", "desert", "wide"):
        n = seeds // 4
        t = run(m.PIER, n, allw, 1.0, every, endless_area=area)
        print("endless", area, "every trick, every slide back |", per_run(t, n), "|", checks(t))
        t = run(m.PIER, n, allw, 1.0, every, veto=False, endless_area=area)
        print("endless", area, "every trick, every slide back, no veto |", per_run(t, n), "|",
              checks(t))
        t = run(m.PIER, n, allw, 1.0, dict(every, mirage={}), veto=False, endless_area=area)
        print("endless", area, "no mirage, every slide back, no veto |", per_run(t, n), "|",
              checks(t))
