#!/usr/bin/env python3
"""Rebuilds the Merr-Sonn JT-12 and HK-47 jetpack client templates from the stock personal jetpack template.

The elite templates differ from the stock one in the customization mapping, and an earlier edit of that mapping crashed
clients when the jetpack was called out. These keep the stock template's structure (so they behave exactly like the
personal jetpack, hover included) and only take the elite name, description and model:

  jetpack_from_stock.py IN.tre OUT.tre
"""
import glob
import os
import re
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tre_tool as T
import saber_schematics as S

CLIENT = os.path.expanduser("~/Games/SWGemu/SWGEmu")
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STAGE = os.path.join(ROOT, "TRE_src", "holocron3")
STOCK = "object/mobile/vehicle/shared_jetpack.iff"
ELITE = ["object/mobile/vehicle/shared_tcg_merr_sonn_jt12_jetpack.iff", "object/mobile/vehicle/shared_tcg_hk47_jetpack.iff"]


def client_original(name):
    """The client's own copy of a file (stock archives only, newest patch first; never our holocron archives)."""
    tres = sorted((p for p in glob.glob(os.path.join(CLIENT, "*.tre")) if os.path.basename(p) not in ("holocron.tre", "holocron2.tre", "holocron3.tre")), reverse=True)
    for t in tres:
        for r in T.open_tre(t):
            if r.name == name:
                T.extract(t, r, "/tmp/_js.bin")
                return open("/tmp/_js.bin", "rb").read()
    raise KeyError(name)


def leaves(root):
    out = []

    def w(nodes):
        for n in nodes:
            if n.children is not None:
                w(n.children)
            elif n.tag == b"XXXX":
                out.append(n)
    w(root)
    return out


def values(data):
    """objectName, detailedDescription and appearanceFilename bytes of an elite template."""
    got = {}
    for n in leaves(S.parse(data)):
        for key in (b"objectName", b"detailedDescription", b"appearanceFilename"):
            if n.data.startswith(key + b"\x00"):
                got[key] = n.data
    assert len(got) == 3, got.keys()
    return got


def build():
    stock = client_original(STOCK)
    made = []
    for name in ELITE:
        vals = values(client_original(name))
        root = S.parse(stock)
        hit = 0
        for n in leaves(root):
            for key, data in vals.items():
                if n.data.startswith(key + b"\x00"):
                    n.data = data
                    hit += 1
        assert hit == 3, (name, hit)
        out = os.path.join(STAGE, name)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, "wb").write(S.dump(root))
        made.append(name)
        print("wrote", name)
    return made


if __name__ == "__main__":
    files = build()
    if len(sys.argv) == 3:
        src, dst = sys.argv[1:]
        tmp = tempfile.mkdtemp(prefix="h3_")
        for r in T.open_tre(src):
            o = os.path.join(tmp, r.name)
            os.makedirs(os.path.dirname(o), exist_ok=True)
            T.extract(src, r, o)
        for f in files:
            shutil.copy(os.path.join(STAGE, f), os.path.join(tmp, f))
        T.build_tre(T.collect_from_dir(tmp), dst)
        print("built", dst)
