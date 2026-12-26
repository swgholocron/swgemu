"""Finds client string keys that the custom server templates refer to (through their client template) but that no client string
file has, so the game would show e.g. monster_name:[atat]. Writes missing_strings.json (stf file -> keys), which
frostfang_horn_templates.py turns into strings in holocron3.tre. lookAtText is skipped: the server sends those names itself."""
import os,re,sys,glob,collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tre_tool as T, build_client_tre as B
C=os.path.expanduser("~/Games/SWGemu/SWGEmu/")
order=[]
for cfg in ("swgemu_live.cfg","user.cfg"):
    for line in open(C+cfg):
        m=re.match(r"\s*searchTree_\d+_(\d+)=(\S+)",line)
        if m: order.append((int(m.group(1)),m.group(2)))
order=[t for _,t in sorted(set(order),reverse=True) if t!="holocron3.tre"]
idx={}
for t in order:
    p=C+t
    if not os.path.exists(p): continue
    for r in T.open_tre(p): idx.setdefault(r.name,(p,r))
def get(n):
    if n not in idx: return None
    p,r=idx[n]; T.extract(p,r,"/tmp/_au.bin"); return open("/tmp/_au.bin","rb").read()
stf={}
def keys(f):
    if f not in stf:
        d=get("string/en/%s.stf"%f)
        try: stf[f]=None if d is None else set(B.stf_parse(d)[3].values())
        except Exception: stf[f]=False
    return stf[f]
root=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","MMOCoreORB","bin","scripts")
cts=collections.defaultdict(set)
for f in glob.glob(root+"/custom_scripts/**/*.lua",recursive=True):
    s=open(f,errors="ignore").read()
    for m in re.findall(r'clientTemplateFileName\s*=\s*"([^"]+)"',s): cts[m].add(os.path.relpath(f,root))
bad=collections.defaultdict(list); ok=0
pat=re.compile(rb"(objectName|detailedDescription)\x00\x01(?:\x01)?(\w+)\x00\x01(\w+)\x00")
for c in sorted(cts):
    d=get(c)
    if d is None: continue
    for fld,f,k in pat.findall(d):
        f=f.decode();k=k.decode()
        ks=keys(f)
        if ks is False: continue
        if ks is None: bad[(f,"<file missing>")].append((fld.decode(),c))
        elif k not in ks: bad[(f,k)].append((fld.decode(),c))
        else: ok+=1
import json
out = collections.defaultdict(list)
for (f, k), v in bad.items():
    if "lookat" in f or any(x[0] == "lookAtText" for x in v) or k == "<file missing>":
        continue
    out[f].append(k)
json.dump({f: sorted(ks) for f, ks in out.items()}, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "missing_strings.json"), "w"), indent=1)
print("ok",ok,"missing",len(bad))
for (f,k),v in sorted(bad.items()): print(f,k,"<-",v[0][0],v[0][1].split("shared_")[-1],len(v))
