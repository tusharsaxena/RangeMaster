#!/usr/bin/env python3
"""spec_reach.py - what each Retail spec's band set is asked, for tests/test_spec_reach.lua (RangeMaster#25).

A class's seeds (defaults/SpellSeeds.lua) serve every spec of the class, and no class-wide check sees
that one spec's spells end elsewhere: a Devourer read in range to 30 yd with spells that reach 25. This
writes tests/spec_reach.lua: for every Retail spec, which of its class's shipped spells it can have,
what stands in for each (an override), each one's range, and MAIN's spell, whose reach is where the
spec's last in-range band has to end.

    python3 tools/seeds/spec_reach.py --build <build>

Run it with the retail seed run (docs/validate-seeds.md), on the build that run pinned, then run the
suite. The tables go to the same git-ignored cache. What it leaves out: a talent or a passive that
lengthens a spell (tests/test_spec_reach.lua carries those that matter), and who has learned what.

Python 3.8+ and its standard library only.
"""

from __future__ import annotations

import argparse
import re
from collections import defaultdict
from pathlib import Path

import seeds

OUT = seeds.REPO / "tests" / "spec_reach.lua"
TABLES = ("SpellName", "SpellMisc", "SpellRange", "ChrClasses", "SkillLineAbility", "ChrSpecialization",
          "SpecializationSpells", "SpecSetMember", "TraitTreeLoadout", "TraitCond", "TraitNode", "TraitNodeEntry",
          "TraitDefinition", "TraitNodeXTraitCond", "TraitNodeGroupXTraitCond", "TraitNodeGroupXTraitNode",
          "TraitNodeXTraitNodeEntry")

# A class's own skill line: an ability on it with no ClassMask is the whole class's.
CLASS_LINE = {840: 1, 800: 2, 795: 3, 921: 4, 804: 5, 796: 6, 924: 7, 904: 8, 849: 9, 829: 10, 798: 11,
              1848: 12, 2810: 13}

# The spell each spec attacks with from furthest away: a caster's filler or main attack, and for a melee
# spec the ranged attack its class's set is drawn for. Picked by hand; the reach is the build's.
MAIN = {
    71: 57755, 72: 57755, 73: 57755,            # Heroic Throw
    65: 20473, 66: 31935, 70: 20271,            # Holy Shock, Avenger's Shield, Judgment
    253: 217200, 254: 19434, 255: 259495,       # Barbed Shot, Aimed Shot, Wildfire Bomb
    259: 185565, 260: 185763, 261: 114014,      # Poisoned Knife, Pistol Shot, Shuriken Toss
    256: 585, 257: 585, 258: 34914,             # Smite, Smite, Vampiric Touch
    250: 47541, 251: 49184, 252: 47541,         # Death Coil, Howling Blast, Death Coil
    262: 188196, 263: 188196, 264: 188196,      # Lightning Bolt
    62: 30451, 63: 133, 64: 116,                # Arcane Blast, Fireball, Frostbolt
    265: 980, 266: 264178, 267: 29722,          # Agony, Demonbolt, Incinerate
    268: 117952, 269: 117952, 270: 117952,      # Crackling Jade Lightning
    102: 78674, 103: 8921, 104: 8921, 105: 5176,  # Starsurge, Moonfire, Moonfire, Wrath
    577: 185123, 581: 204157, 1480: 473662,     # Throw Glaive, Throw Glaive, Consume
    1467: 362969, 1468: 361469, 1473: 395160,   # Azure Strike, Living Flame, Eruption
}


def _rows(tables: dict, name: str):
    return seeds.iter_csv(tables[name])


def _pairs(tables: dict, name: str, key: str, value: str) -> dict:
    out = defaultdict(set)
    for row in _rows(tables, name):
        out[seeds._int(row[key])].add(seeds._int(row[value]))
    return out


def read_specs(tables: dict) -> dict:
    """`{specID: (name, classID)}`: the real specs, without each class's Initial one."""
    return {seeds._int(r["ID"]): (r["Name_lang"], seeds._int(r["ClassID"])) for r in _rows(tables, "ChrSpecialization")
            if 1 <= seeds._int(r["ClassID"]) <= 13 and seeds._int(r["OrderIndex"]) < 4}


def read_talents(tables: dict, specs: dict):
    """Each talent a spec's tree shows: `(specID, spell, the spell on the button, what it replaces)`."""
    members = _pairs(tables, "SpecSetMember", "SpecSet", "ChrSpecializationID")
    trees = _pairs(tables, "TraitTreeLoadout", "TraitTreeID", "ChrSpecializationID")
    conds = {seeds._int(r["ID"]): seeds._int(r["SpecSetID"]) for r in _rows(tables, "TraitCond")
             if seeds._int(r["CondType"]) == 1}
    node_conds = _pairs(tables, "TraitNodeXTraitCond", "TraitNodeID", "TraitCondID")
    group_conds = _pairs(tables, "TraitNodeGroupXTraitCond", "TraitNodeGroupID", "TraitCondID")
    groups = _pairs(tables, "TraitNodeGroupXTraitNode", "TraitNodeID", "TraitNodeGroupID")
    entries = _pairs(tables, "TraitNodeXTraitNodeEntry", "TraitNodeID", "TraitNodeEntryID")
    definition = {seeds._int(r["ID"]): seeds._int(r["TraitDefinitionID"]) for r in _rows(tables, "TraitNodeEntry")}
    spells = {seeds._int(r["ID"]): tuple(seeds._int(r[k]) for k in ("SpellID", "VisibleSpellID", "OverridesSpellID"))
              for r in _rows(tables, "TraitDefinition")}
    for row in _rows(tables, "TraitNode"):
        node, tree = seeds._int(row["ID"]), seeds._int(row["TraitTreeID"])
        if tree not in trees:
            continue
        on = set(node_conds[node]).union(*(group_conds[g] for g in groups[node]))
        shown = [members[conds[c]] for c in on if conds.get(c)]
        who = set().union(*shown) if shown else trees[tree]
        for entry in entries[node]:
            for spec in who & set(specs):
                if definition.get(entry) in spells:
                    yield (spec,) + spells[definition[entry]]


def read_spellbooks(tables: dict, specs: dict):
    """`(has, over)`: the spells a spec can have, and what replaces a spell there."""
    has, over = defaultdict(set), defaultdict(dict)
    for row in _rows(tables, "SkillLineAbility"):
        spell, mask = seeds._int(row["Spell"]), seeds._int(row["ClassMask"])
        line = CLASS_LINE.get(seeds._int(row["SkillLine"]))
        for spec, (_name, cls) in specs.items():
            if (mask == 1 << (cls - 1) and seeds._int(row["AcquireMethod"]) in (1, 2, 3)) or (not mask and line == cls):
                has[spec].add(spell)
    # A spec passive can stand for the spell it teaches (394932 is Assassination's Shadowstep 36554).
    shows = {seeds._int(r["SpellID"]): seeds._int(r["VisibleSpellID"]) for r in _rows(tables, "TraitDefinition")
             if seeds._int(r["VisibleSpellID"])}
    for row in _rows(tables, "SpecializationSpells"):
        spec, spell, old = (seeds._int(row[k]) for k in ("SpecID", "SpellID", "OverridesSpellID"))
        if spec in specs:
            has[spec].update((spell, shows.get(spell, spell)))
            if old:
                over[spec][old] = spell
    for spec, spell, shown, old in read_talents(tables, specs):
        has[spec].update((spell, shown))
        if old:
            over[spec].setdefault(old, spell)
    return has, over


def shipped_ids(classes: dict, cls: str) -> list:
    """Every anchor id of a class, its specs' own lists with it; the friendly ones are another set's."""
    return sorted({i for lst, ids in classes[cls].items() if lst not in ("chips", "ladder", "friendly") for i in ids})


def spec_row(spec: int, name: str, cls: str, ids: list, has: set, over: dict, facts) -> dict:
    def reach(spell):
        rng = facts.range_of(spell, "hostile")
        return (rng[2], rng[3]) if rng else (0, 0)

    known, swaps = set(), {}
    for spell in ids:
        new = over.get(spell)
        if new and reach(new)[1] > 0:
            known.update((spell, new))
            swaps[spell] = new
        elif spell in has:
            known.add(spell)
    main = MAIN[spec]
    return {"spec": spec, "name": name, "class": cls, "main": main, "reach": reach(main)[1], "known": sorted(known),
            "over": swaps, "spells": {s: (facts.names.get(s, ""),) + reach(s) for s in sorted(known | {main})}}


def render(build: str, rows: list, asked: dict) -> str:
    out = ["-- tests/spec_reach.lua -- GENERATED by tools/seeds/spec_reach.py; do not edit by hand.",
           "-- Every Retail spec's share of its class's shipped spells, on wow %s (RangeMaster#25)." % build,
           "-- main: the spell whose reach the last in-range band ends at. spells: { name, min yd, max yd }.",
           "-- over: what stands in for a spell on that spec. The second table is the spells this was made for, so",
           "-- the suite can say when the seeds moved on. Read by tests/test_spec_reach.lua.", "return {"]
    for r in rows:
        out.append('  { spec = %d, class = "%s", name = "%s", main = %d, reach = %g,'
                   % (r["spec"], r["class"], r["name"], r["main"], r["reach"]))
        out.append("    known = { %s }," % ", ".join(map(str, r["known"])))
        out.append("    over = { %s }," % ", ".join("[%d] = %d" % kv for kv in sorted(r["over"].items())))
        out.append("    spells = {")
        out += ['      [%d] = { "%s", %g, %g },' % ((s,) + v) for s, v in r["spells"].items()]
        out.append("    } },")
    out.append("}, {")
    out += ["  %s = { %s }," % (cls, ", ".join(map(str, ids))) for cls, ids in sorted(asked.items())]
    return "\n".join(out + ["}", ""])


def build_rows(tables: dict, seeds_path: Path) -> list:
    specs = read_specs(tables)
    if set(specs) != set(MAIN):
        raise SystemExit("The build's specs and MAIN differ: %s" % sorted(set(specs) ^ set(MAIN)))
    classes = seeds.read_seeds(seeds_path)["retail"]["classes"]
    files = {seeds._int(r["ID"]): r["Filename"] for r in _rows(tables, "ChrClasses")}
    has, over = read_spellbooks(tables, specs)
    facts = Reach(tables)
    return [spec_row(k, specs[k][0], files[specs[k][1]], shipped_ids(classes, files[specs[k][1]]), has[k], over[k], facts)
            for k in sorted(specs, key=lambda k: (specs[k][1], k))]


class Reach:
    """Names and ranges, read as seeds.py's Facts reads them."""

    def __init__(self, tables: dict):
        self.names = {seeds._int(r["ID"]): r["Name_lang"] for r in _rows(tables, "SpellName")}
        ranges = {seeds._int(r["ID"]): (seeds._num(r["RangeMin_0"]), seeds._num(r["RangeMax_0"]))
                  for r in _rows(tables, "SpellRange")}
        self.index = {seeds._int(r["SpellID"]): (seeds._int(r["RangeIndex"]), "") + ranges.get(seeds._int(r["RangeIndex"]), (0, 0))
                      for r in _rows(tables, "SpellMisc") if seeds._int(r["DifficultyID"]) == 0}

    def range_of(self, spell: int, _side: str):
        return self.index.get(spell)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--build", required=True, help="the wow build the retail seed run pinned")
    build = parser.parse_args().build
    if not re.match(r"^\d+(\.\d+){3}$", build):
        raise SystemExit("--build wants a full build, like 12.1.7.71586")
    tables = {t: seeds.fetch_table(t, build, seeds.CACHE_DIR) for t in TABLES}
    rows = build_rows(tables, seeds.SEEDS_FILE)
    classes = seeds.read_seeds(seeds.SEEDS_FILE)["retail"]["classes"]
    seeds.write_repo_text(OUT, render(build, rows, {cls: shipped_ids(classes, cls) for cls in classes}))
    print("%s: %d specs on %s" % (OUT.relative_to(seeds.REPO), len(rows), build))


if __name__ == "__main__":
    main()
