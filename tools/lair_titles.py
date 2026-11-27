#!/usr/bin/env python3
"""Builds string/en/lair_mission_title.stf: one "Destroy the <lair name>" line per entry of the lair names (lair_n.stf).

The mission browser shows a mission's title from a string table entry, so destroy missions can only show a readable
lair name if there is an entry with that text. The server points the mission title at lair_mission_title:<same key as
lair_n> (see MissionManagerImplementation::setDestroyMissionTitle).

Usage: lair_titles.py <lair_n.stf> [<more lair_n.stf> ...] <out.stf>
Later lair_n files fill in keys the earlier ones lack, so pass the stock copies as well as ours.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_client_tre as B


def title_for(name):
    for article in ("a ", "an ", "the "):
        if name.lower().startswith(article):
            name = name[len(article):]
            break
    return "Destroy the " + name


def main():
    *sources, out = sys.argv[1:]
    names = {}
    for path in sources:
        for key, text in B.stf_map(open(path, "rb").read()).items():
            names.setdefault(key, text)

    keys = sorted(names)
    ents = {i + 1: [0xFFFFFFFF, title_for(names[k])] for i, k in enumerate(keys)}
    stf_names = {i + 1: k for i, k in enumerate(keys)}
    order = list(range(1, len(keys) + 1))
    open(out, "wb").write(B.stf_build(1, len(keys) + 1, ents, stf_names, order, order))
    print("wrote %s: %d titles, e.g. %s -> %s" % (out, len(keys), keys[0], ents[1][1]))


if __name__ == "__main__":
    main()
