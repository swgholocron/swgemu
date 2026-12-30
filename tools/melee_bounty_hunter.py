#!/usr/bin/env python3
"""Melee Bounty Hunter (combat_meleebountyhunter): a 1:1 clone of the ranged Bounty Hunter with the ranged lines swapped for melee.

Every box copies the ranged box it stands in for: same prerequisites shape, credits, skill points, XP cost and cap, titles.
Only the weapon side changes:
    investigation (4)        unchanged (missions, droids, tracking); the ranged damage mitigation commands become melee ones
    droidcontrol  (carbine)  -> 1hsword   (XP: one-hand melee specialization)
    droidresponse (pistol)   -> 2hsword   (XP: two-hand melee specialization)
    support       (heavy)    -> polearm   (XP: polearm specialization)
    novice needs the Brawler master box where the ranged one needs the Marksman master box
The display names and descriptions are the ones Flurry shipped (SanctFlurry TRE/sanctuary_master.tre).

Called by overlay_horn.py: add_rows(table) on the skills table, add_strings(tmp, client_dir) on the extracted archive.
"""
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_client_tre as B
import tre_tool as T

FLURRY = os.path.expanduser("~/Projects/swgemu-compare/SanctFlurry TRE/sanctuary_master.tre")
PREFIX = "combat_meleebountyhunter"
RANGED = "combat_bountyhunter"

LINES = {"droidcontrol": "1hsword", "droidresponse": "2hsword", "support": "polearm"}
XP = {"droidcontrol": "combat_meleespecialize_onehand", "droidresponse": "combat_meleespecialize_twohand", "support": "combat_meleespecialize_polearm"}
WEAPON = {"droidcontrol": "onehandmelee", "droidresponse": "twohandmelee", "support": "polearm"}

# Ranged command -> melee command. Every melee command is one the stock melee boxes already grant.
COMMANDS = {
    "underHandShot": "melee1hScatterHit1", "knockdownFire": "melee1hDizzyHit2", "confusionShot": "melee1hSpinAttack2",
    "bleedingShot": "melee2hArea1", "eyeShot": "melee2hHeadHit2", "torsoShot": "melee2hHeadHit3",
    "fireLightningSingle1": "polearmStun2", "fireLightningCone1": "polearmLegHit2", "fireLightningSingle2": "polearmArea2",
    "sprayShot": "melee1hBodyHit3", "fastBlast": "melee2hSweep2", "fireLightningCone2": "polearmSweep2",
    "ranged_damage_mitigation_1": "melee_damage_mitigation_1", "ranged_damage_mitigation_2": "melee_damage_mitigation_2",
    "ranged_damage_mitigation_3": "melee_damage_mitigation_3",
    "cert_pistol_scatter": "", "cert_rifle_lightning": "",   # ranged weapon certifications
}


NOVICE_CERTS = ["cert_baton_stun", "cert_sword_2h_maul", "cert_lance_vibrolance"]


def melee_name(name):
    if name == RANGED or name.startswith(RANGED + "_"):
        rest = name[len(RANGED):]
        m = re.match(r"_(droidcontrol|droidresponse|support)_(\d\d)$", rest)
        if m:
            return "%s_%s_%s" % (PREFIX, LINES[m.group(1)], m.group(2))
        return PREFIX + rest
    return name


def melee_list(s):
    return ",".join(melee_name(x) for x in s.split(",")) if s else s


def mods_for(line, mods):
    out = []
    for m in mods.split(","):
        if not m:
            continue
        k, v = m.split("=")
        if line is None:
            # profession-wide boxes: the novice's heavy weapon mods follow the polearm, the master's per-weapon mods all three
            k = {"heavy_rifle_lightning_accuracy": "polearm_accuracy", "heavy_rifle_lightning_speed": "polearm_speed",
                 "private_heavyweapon_combat_difficulty": "private_polearm_combat_difficulty", "ranged_defense": "melee_defense",
                 "pistol_accuracy": "twohandmelee_accuracy", "carbine_accuracy": "onehandmelee_accuracy",
                 "private_carbine_difficulty": "private_onehandmelee_combat_difficulty",
                 "private_pistol_difficulty": "private_twohandmelee_combat_difficulty"}.get(k, k)
        else:
            w = WEAPON[line]
            k = k.replace("heavy_rifle_lightning_", w + "_").replace("private_heavyweapon_combat_difficulty", "private_%s_combat_difficulty" % w)
            k = re.sub(r"^(carbine|pistol)_", w + "_", k)
            k = re.sub(r"^private_(carbine|pistol)_combat_difficulty$", "private_%s_combat_difficulty" % w, k)
        out.append("%s=%s" % (k, v))
    return ",".join(out)


def add_rows(table):
    cols = table.cols
    c = {n: cols.index(n) for n in cols}
    table.rows = [r for r in table.rows if not r[0].startswith(PREFIX)]
    new = []
    for src in [r for r in table.rows if r[0] == RANGED or r[0].startswith(RANGED + "_")]:
        row = list(src)
        name = src[0]
        m = re.match(RANGED + r"_(droidcontrol|droidresponse|support)_\d\d$", name)
        line = m.group(1) if m else None
        row[c["NAME"]] = melee_name(name)
        row[c["PARENT"]] = melee_name(src[c["PARENT"]]) if src[c["PARENT"]] != "combat" else "combat"
        reqs = melee_list(src[c["SKILLS_REQUIRED"]])
        if name == RANGED + "_novice":
            reqs = reqs.replace("combat_marksman_master", "combat_brawler_master")
        row[c["SKILLS_REQUIRED"]] = reqs
        if line:
            row[c["XP_TYPE"]] = XP[line]
        cmds = [COMMANDS.get(x, x) for x in src[c["COMMANDS"]].split(",") if x]
        row[c["COMMANDS"]] = ",".join(x for x in cmds if x)
        row[c["SKILL_MODS"]] = mods_for(line, src[c["SKILL_MODS"]])
        if name == RANGED + "_novice":
            # the ranged novice's 1600 unlocks the heavy weapons; on the polearm that would be weapon level 17 for free
            row[c["SKILL_MODS"]] = row[c["SKILL_MODS"]].replace("private_polearm_combat_difficulty=1600", "private_polearm_combat_difficulty=100")
        if name == RANGED + "_novice":
            # the weapons the ranged novice certifies are Bounty Hunter ones; here it is the one-hand, two-hand and polearm novice weapons
            row[c["COMMANDS"]] = ",".join(NOVICE_CERTS)
        if name == RANGED + "_droidresponse_03":
            row[c["COMMANDS"]] = "cert_sword_2h_scythe"   # the 2H sword line's own certification box
        new.append(row)
    table.rows += new
    return len(new)


def stf_entries(table):
    """Flurry's skl_n / skl_t / skl_d text for the profession, as {table: {key: text}}."""
    recs = {r.name: r for r in T.open_tre(FLURRY)}
    out = {}
    for t in ("skl_n", "skl_t", "skl_d"):
        n = "string/en/%s.stf" % t
        tmp = "/tmp/_mbh_%s.stf" % t
        T.extract(FLURRY, recs[n], tmp)
        ver, nxt, ents, names, order, ent_order = B.stf_parse(open(tmp, "rb").read())
        os.remove(tmp)
        out[t] = {names[i]: ents[i][1] for i in order if names[i].startswith(PREFIX)}
    return out


def stf_with(base, entries):
    ver, nxt, ents, names, order, ent_order = B.stf_parse(base)
    by_name = {names[i]: i for i in order}
    nxt = max(nxt, max(ents) + 1 if ents else 1)
    for key, text in entries.items():
        if key in by_name:
            ents[by_name[key]][1] = text
        else:
            ents[nxt] = [0xFFFFFFFF, text]
            names[nxt] = key
            order.append(nxt)
            ent_order.append(nxt)
            nxt += 1
    return B.stf_build(ver, nxt, ents, names, order, ent_order)


def client_effective(client_dir, name):
    cfg = open(os.path.join(client_dir, "swgemu_live.cfg")).read()
    prio = {t: int(n) for n, t in re.findall(r"searchTree_00_(\d+)=(\S+\.tre)", cfg) if t != "holocron3.tre"}
    for tre in sorted(prio, key=lambda t: -prio[t]):
        path = os.path.join(client_dir, tre)
        if not os.path.exists(path):
            continue
        for r in T.open_tre(path):
            if r.name == name:
                tmp = "/tmp/_mbh_client.bin"
                T.extract(path, r, tmp)
                data = open(tmp, "rb").read()
                os.remove(tmp)
                return data
    return None


def add_strings(tmp, client_dir):
    entries = stf_entries(None)
    for t, ents in entries.items():
        p = os.path.join(tmp, "string/en/%s.stf" % t)
        data = stf_with(open(p, "rb").read(), ents)
        open(p, "wb").write(data)
        print("%s +%d keys" % (t, len(ents)))
    # the trainer's greeting is the stock Bounty Hunter trainer's
    p = os.path.join(tmp, "string/en/skill_teacher.stf")
    base = open(p, "rb").read() if os.path.exists(p) else client_effective(client_dir, "string/en/skill_teacher.stf")
    ver, nxt, ents, names, order, ent_order = B.stf_parse(base)
    text = next(ents[i][1] for i in order if names[i] == "trainer_bountyhunter")
    os.makedirs(os.path.dirname(p), exist_ok=True)
    data = stf_with(base, {"trainer_meleebountyhunter": text})
    open(p, "wb").write(data)
    print("skill_teacher +1 key")
    rename_professions(tmp, client_dir)


# The two Bounty Hunter professions are told apart by their weapons.
MELEE_NAME = "Brawler Bounty Hunter"
RANGED_NAME = "Marksman Bounty Hunter"
RANGED_OVERRIDES = {
    "skl_n": {"combat_bountyhunter": RANGED_NAME, "combat_bountyhunter_novice": "Novice " + RANGED_NAME,
              "combat_bountyhunter_master": "Master " + RANGED_NAME},
    "skl_t": {"combat_bountyhunter": RANGED_NAME, "combat_bountyhunter_novice": "Novice " + RANGED_NAME,
              "combat_bountyhunter_master": "Master " + RANGED_NAME},
    "city/city": {"st_bountyhunter": RANGED_NAME + " (Trainer)", "st_meleebountyhunter": MELEE_NAME + " (Trainer)"},
    "mob/creature_names": {"trainer_bountyhunter": "a " + RANGED_NAME + " trainer",
                           "trainer_meleebountyhunter": "a " + MELEE_NAME + " trainer"},
}


def rename_professions(tmp, client_dir):
    """Melee profession text says Brawler Bounty Hunter; the ranged one becomes Marksman Bounty Hunter."""
    for t in ("skl_n", "skl_t", "skl_d", "skill_teacher"):
        p = os.path.join(tmp, "string/en/%s.stf" % t)
        ver, nxt, ents, names, order, ent_order = B.stf_parse(open(p, "rb").read())
        changed = {names[i]: ents[i][1].replace("Melee Bounty Hunter", MELEE_NAME) for i in order if "Melee Bounty Hunter" in ents[i][1]}
        if changed:
            data = stf_with(open(p, "rb").read(), changed)
            open(p, "wb").write(data)
            print("%s: %d melee names" % (t, len(changed)))
    for t, ents in RANGED_OVERRIDES.items():
        name = "string/en/%s.stf" % t
        p = os.path.join(tmp, name)
        base = open(p, "rb").read() if os.path.exists(p) else client_effective(client_dir, name)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        data = stf_with(base, ents)
        open(p, "wb").write(data)
        print("%s: %d names" % (t, len(ents)))
