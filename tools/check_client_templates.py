#!/usr/bin/env python3
"""List server object templates the game client cannot create (their items, schematics or mobiles show up invisible).

The client only creates an object whose shared template path is in its misc/object_template_crc_string_table.iff. A server
template whose clientTemplateFileName is not in that table still exists on the server (it counts towards inventory capacity
and "Your inventory is full"), but the client drops it. Fix: point clientTemplateFileName at a stock template that is in
the table (the name and stats still come from the server), or add the template to the table in the TRE.

The client's archives are searched in the order of its swgemu_live.cfg / user.cfg (the highest searchTree number wins).

Usage: check_client_templates.py [client_dir] [scripts_dir]
  client_dir   default ~/Games/SWGemu/SWGEmu
  scripts_dir  default MMOCoreORB/bin/scripts (next to this tools folder)
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tre_tool as T

client = os.path.expanduser(sys.argv[1] if len(sys.argv) > 1 else "~/Games/SWGemu/SWGEmu").rstrip("/") + "/"
scripts = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "MMOCoreORB", "bin", "scripts")

order = []
for cfg in ("swgemu_live.cfg", "user.cfg"):
    path = client + cfg
    if os.path.exists(path):
        for line in open(path):
            m = re.match(r"\s*searchTree_\d+_(\d+)=(\S+)", line)
            if m:
                order.append((int(m.group(1)), m.group(2)))
order.sort()

table = None
for _, name in order:
    if os.path.exists(client + name):
        for r in T.open_tre(client + name):
            if r.name == "misc/object_template_crc_string_table.iff":
                with open(client + name, "rb") as f:
                    f.seek(r.file_offset)
                    table = (name, T._uncompress_block(f, r.compression_type, r.compressed_size, r.uncompressed_size))

if table is None:
    sys.exit("no object_template_crc_string_table.iff found in the client archives")

known = set(s.decode("latin1") for s in re.findall(rb"object/[A-Za-z0-9_/\.\-]+\.iff", table[1]))
print("client CRC table from", table[0], "-", len(known), "templates")

used = {}
for base in ("object", "custom_scripts/object"):
    for dp, _, fs in os.walk(os.path.join(scripts, base)):
        for f in fs:
            if f.endswith(".lua"):
                p = os.path.join(dp, f)
                for m in re.finditer(r'clientTemplateFileName\s*=\s*"([^"]+)"', open(p, errors="replace").read()):
                    used[m.group(1)] = os.path.relpath(p, scripts)

missing = sorted(c for c in used if c not in known)
print(len(used), "client templates used by the server,", len(missing), "not in the client table")
for m in missing:
    print("  ", m, "<-", used[m])
sys.exit(1 if missing else 0)
