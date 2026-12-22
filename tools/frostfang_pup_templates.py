#!/usr/bin/env python3
"""Client templates for the Frostfang Pup (Life Day festival pet deed): a pet deed and a pet control device that show a wampa.

The client has no wampa pet deed or control device, so both are copies of the stock Woolamander ones with their model
(appearanceFilename) switched to appearance/wampa.sat. They are written into TRE_src/holocron3/ together with a copy of
the client's object template CRC table that also lists them (the client only creates objects whose template is in that
table). Rebuild and deploy holocron3.tre afterwards (python3 tools/tre_tool.py build TRE_src/holocron3 TRE/holocron3.tre).
"""
import glob
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tre_tool as T
import saber_schematics as S
import build_client_tre as B

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STAGE = os.path.join(ROOT, "TRE_src", "holocron3")
CRC_SRC = os.path.join(ROOT, "TRE_src", "holocron", "misc", "object_template_crc_string_table.iff")
CLIENT = os.path.expanduser("~/Games/SWGemu/SWGEmu")

COPIES = {
    "object/tangible/deed/pet_deed/shared_frostfang_pup_deed.iff": "object/tangible/deed/pet_deed/shared_woolamander_deed.iff",
    "object/intangible/pet/shared_frostfang_pup_hue.iff": "object/intangible/pet/shared_woolamander_hue.iff",
}
MODEL = b"appearance/wampa.sat"
STF_FILE = "frostfang_n"
STF_KEY = "wampa"
STF_NAME = "Wampa"  # shown as "Variation Of" on the deed; the stock one says Woolamander


def find(name):
    for t in sorted(glob.glob(os.path.join(CLIENT, "*.tre"))):
        recs = {r.name: r for r in T.open_tre(t)}
        if name in recs:
            T.extract(t, recs[name], "/tmp/_fp.bin")
            return open("/tmp/_fp.bin", "rb").read()
    raise KeyError(name)


def walk(nodes, fn):
    for n in nodes:
        if n.tag == b"FORM":
            walk(n.children, fn)
        else:
            fn(n)


def make_template(new, stock):
    root = S.parse(find(stock))
    hit = []

    def edit(n):
        if n.tag == b"XXXX" and n.data.startswith(b"objectName\x00"):
            n.data = b"objectName\x00\x01\x01" + STF_FILE.encode() + b"\x00\x01" + STF_KEY.encode() + b"\x00"
            hit.append(1)
        elif n.tag == b"XXXX" and n.data.startswith(b"appearanceFilename\x00"):
            n.data = b"appearanceFilename\x00\x01" + MODEL + b"\x00"
            hit.append(1)

    walk(root, edit)
    assert hit, "no appearanceFilename in " + stock
    out = os.path.join(STAGE, new)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(S.dump(root))
    print("wrote", new)


def make_stf():
    path = os.path.join(STAGE, "string", "en", STF_FILE + ".stf")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "wb").write(B.stf_build(1, 2, {1: [0xFFFFFFFF, STF_NAME]}, {1: STF_KEY}, [1], [1]))
    print("wrote", path)


def add_crc_entries(names):
    d = open(CRC_SRC, "rb").read()
    pos, ch, order = 24, {}, []
    while pos < len(d):
        tag = d[pos:pos + 4]
        sz = struct.unpack(">I", d[pos + 4:pos + 8])[0]
        ch[tag] = d[pos + 8:pos + 8 + sz]
        order.append(tag)
        pos += 8 + sz
    n = struct.unpack("<I", ch[b"DATA"])[0]
    crcs = list(struct.unpack("<%dI" % n, ch[b"CRCT"]))
    offs = list(struct.unpack("<%dI" % n, ch[b"STRT"]))
    for name in names:
        crc = T.swg_name_crc(name)
        if crc in crcs:
            continue
        new_off = len(ch[b"STNG"])
        i = next((k for k, c in enumerate(crcs) if c > crc), len(crcs))
        crcs.insert(i, crc)
        offs.insert(i, new_off)
        ch[b"STNG"] = ch[b"STNG"] + name.encode() + b"\x00"
    ch[b"DATA"] = struct.pack("<I", len(crcs))
    ch[b"CRCT"] = struct.pack("<%dI" % len(crcs), *crcs)
    ch[b"STRT"] = struct.pack("<%dI" % len(crcs), *offs)
    body = b"".join(t + struct.pack(">I", len(ch[t])) + ch[t] for t in order)
    inner = b"0000" + body
    out = d[:12] + b"FORM" + struct.pack(">I", len(inner)) + inner
    out = b"FORM" + struct.pack(">I", len(out) - 8) + out[8:]
    path = os.path.join(STAGE, "misc", "object_template_crc_string_table.iff")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "wb").write(out)
    print("crc table now lists", len(crcs), "templates")


if __name__ == "__main__":
    for new, stock in COPIES.items():
        make_template(new, stock)
    make_stf()
    add_crc_entries(list(COPIES))
