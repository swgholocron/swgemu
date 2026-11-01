#!/usr/bin/env python3
"""Read and rewrite datatables/skill/skills.iff (an IFF DTII data table).

  skills_table.py roundtrip <skills.iff>   check that reading and writing gives back identical bytes
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import saber_schematics as S


def _find(nodes, tag):
    for n in nodes:
        if n.tag == tag:
            return n
        if n.tag == b"FORM":
            hit = _find(n.children, tag)
            if hit is not None:
                return hit
    return None


class Table:
    def __init__(self, data):
        self.root = S.parse(data)
        cols = _find(self.root, b"COLS")
        types = _find(self.root, b"TYPE")
        self.rows_node = _find(self.root, b"ROWS")
        n = struct.unpack("<I", cols.data[:4])[0]
        self.cols = [x.decode() for x in cols.data[4:].split(b"\x00")[:n]]
        self.types = [x.decode() for x in types.data.split(b"\x00")[:n]]
        rb = self.rows_node.data
        rn = struct.unpack("<I", rb[:4])[0]
        p = 4
        self.rows = []
        for _ in range(rn):
            row = []
            for t in self.types:
                if t[0] in ("s", "c", "p", "z"):
                    e = rb.index(b"\x00", p)
                    row.append(rb[p:e].decode("latin1"))
                    p = e + 1
                elif t[0] == "f":
                    row.append(struct.unpack("<f", rb[p:p + 4])[0])
                    p += 4
                else:
                    row.append(struct.unpack("<i", rb[p:p + 4])[0])
                    p += 4
            self.rows.append(row)
        assert p == len(rb), "unparsed bytes at the end of ROWS"

    def serialize(self):
        out = struct.pack("<I", len(self.rows))
        for row in self.rows:
            for t, v in zip(self.types, row):
                if t[0] in ("s", "c", "p", "z"):
                    out += v.encode("latin1") + b"\x00"
                elif t[0] == "f":
                    out += struct.pack("<f", v)
                else:
                    out += struct.pack("<i", v)
        self.rows_node.data = out
        return S.dump(self.root)

    def index(self, name):
        return self.cols.index(name)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "roundtrip":
        raw = open(sys.argv[2], "rb").read()
        t = Table(raw)
        ok = t.serialize() == raw
        print("roundtrip %s: %d rows, identical=%s" % (sys.argv[2], len(t.rows), ok))
        sys.exit(0 if ok else 1)
    print(__doc__)
