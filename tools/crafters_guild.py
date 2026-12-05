#!/usr/bin/env python3
"""Generates the Crafting Guild professions (Jack of All Trades, Outfitter, Master of All Trades) into TRE_src/holocron3.

Every skill box is built from the stock crafting boxes it stands in for, so schematics, commands and skill mods
always match the source professions. Run it again after any change to the source skills.iff.

  crafters_guild.py build [client_dir]   write the staging files, then build the archives:
                                             TRE_src/holocron3/...                         staged client data
                                             TRE/pending/holocron3.tre                     archive (server and client)
                                             MMOCoreORB/src/.../CraftersGuildSkills.h      stock skill -> guild box table
                                             custom_scripts/.../crafters_guild_skills.lua  trainer skill lists

Tier I   Jack of All Trades     the Artisan tree, box for box. Novice costs all 250 skill points, every other box 0.
Tier II  Outfitter              the 8 novice boxes, then ranks 01-02 of architect, armorsmith, weaponsmith, shipwright,
                                droid engineer, chef, tailor and merchant, paired into four trees.
Tier III Master of All Trades   ranks 03-04 of the same trees; the final box holds all 8 master boxes.
Every box past the novice costs Crafting Guild Experience (crafting_guild): 5.5% of the Grey Jedi scale.
"""
import os
import re
import sys
from collections import OrderedDict, defaultdict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_client_tre as B
import skills_table as ST
import tre_tool as T

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "TRE_src/holocron")
STAGE = os.path.join(ROOT, "TRE_src/holocron3")
OUT_TRE = os.path.join(ROOT, "TRE/pending/holocron3.tre")
CPP_TABLE = os.path.join(ROOT, "MMOCoreORB/src/server/zone/objects/player/CraftersGuildSkills.h")
LUA_TABLE = os.path.join(ROOT, "MMOCoreORB/bin/scripts/custom_scripts/screenplays/crafters_guild/crafters_guild_skills.lua")
DEFAULT_CLIENT = os.path.expanduser("~/Games/SWGemu/SWGEmu")

XP_TYPE = "crafting_guild"
XP_NAME = "Crafting Guild Experience"
XP_LIMIT = 50000000
GREY_JEDI_NOVICE = "combat_jedi_novice"
# Granted in full by Novice Jack of All Trades instead of being spread over the Tier I boxes (players asked for the
# whole surveying total up front).
FRONT_LOADED_MODS = ["surveying"]
# Credit costs, see Builder.set_credits.
CREDITS_NOVICE, CREDITS_BOX_BASE, CREDITS_MASTER = 5000, 5000, 10000

ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII"]
CRAFTERS = ["architect", "armorsmith", "weaponsmith", "shipwright", "droidengineer", "chef", "tailor", "merchant"]
NICE = {"architect": "architect", "armorsmith": "armorsmith", "weaponsmith": "weaponsmith", "shipwright": "shipwright",
        "droidengineer": "droid engineer", "chef": "chef", "tailor": "tailor", "merchant": "merchant"}

# Tier I trees: guild tree -> Artisan tree, box subtitles I-IV (IV is the title).
TIER1_TREES = [
    ("tinkering", "Tinkering", "engineering", ["Spare Parts", "Hydrospanner", "Fabricator", "Tinker"],
     "Tinkering covers tools, devices and the small machine parts every other trade is built on."),
    ("homesteading", "Homesteading", "domestic", ["Hearthside", "Homespun", "Housewright", "Homesteader"],
     "Homesteading covers the domestic crafts: cloth, food and the comforts of home."),
    ("bartering", "Bartering", "business", ["Haggler", "Peddler", "Broker", "Barterer"],
     "Bartering covers the business side of the trade: vendors, storefronts and turning goods into credits."),
    ("prospecting", "Prospecting", "survey", ["Rock Hound", "Ore Seeker", "Deep Core", "Prospector"],
     "Prospecting covers finding, surveying and sampling the raw resources every crafter needs."),
]

# Tier II / III trees: guild tree -> (profession A, its 4 trees), (profession B, its 4 trees).
PAIRED_TREES = [
    ("armory", "Armory", ("armorsmith", ["personal", "heavy", "deflectors", "complexity"]),
     ("weaponsmith", ["melee", "firearms", "munitions", "techniques"]),
     "The Armory joins the armorsmith's and weaponsmith's trades: armor, deflectors, blades, blasters and munitions."),
    ("machinist", "Machinist", ("droidengineer", ["production", "techniques", "refinement", "blueprints"]),
     ("shipwright", ["engineering", "propulsion", "systems", "defense"]),
     "The Machinist joins the droid engineer's and shipwright's trades: droids, hulls, engines and ship systems."),
    ("hearth", "Hearth", ("chef", ["dish", "dessert", "drink", "techniques"]),
     ("tailor", ["casual", "field", "formal", "production"]),
     "The Hearth joins the chef's and tailor's trades: food and drink, and clothing for every occasion."),
    ("commerce", "Commerce", ("architect", ["production", "techniques", "harvesting", "blueprints"]),
     ("merchant", ["advertising", "sales", "hiring", "management"]),
     "Commerce joins the architect's and merchant's trades: buildings and harvesters, vendors and storefronts."),
]
TIER2_NAMES = {
    "armory": ["Forge Hand", "Tempering", "Plate and Barrel", "Steelwright"],
    "machinist": ["Servo Wrangler", "Hull Plating", "Circuit Weaver", "Gearwright"],
    "hearth": ["Galley Cook", "Needle and Thread", "Cantina Fare", "Hearthkeeper"],
    "commerce": ["Plot Surveyor", "Market Crier", "Groundbreaker", "Dealmaker"],
}
TIER3_NAMES = {
    "armory": ["Durasteel", "Blastwright", "Shieldbearer", "Forgemaster"],
    "machinist": ["Astromech", "Hyperdrive", "Spaceframe", "Starwright"],
    "hearth": ["Gourmand", "Couturier", "Banquet", "Hearthmaster"],
    "commerce": ["City Planner", "Trade Route", "Holdings", "Trade Baron"],
}

TIERS = [
    {
        "key": "crafting_guild_joat", "parent": "crafting", "trainer": "trainer_craftingguild_tradesmaster",
        "name": "Jack of All Trades",
        "desc": "Few crafters ever learn more than one trade well. A Jack of All Trades sets every other calling aside to "
                "learn them all, under the eye of the Crafting Guild. Training begins with the foundations every crafter "
                "shares: tinkering, homesteading, bartering and prospecting.",
        "novice": ("Novice Jack of All Trades",
                   "The first step on the Crafting Guild's road. A Novice Jack of All Trades can survey, sample and craft the "
                   "basic items every trade is built on. The Guild asks for everything a crafter has: this training takes "
                   "all 250 skill points."),
        "master": ("Adept of All Trades",
                   "An Adept of All Trades has mastered the foundations of every craft and may now train as an Outfitter."),
        "xp": (0, [5500, 11000, 16500, 22000], 27500),
    },
    {
        "key": "crafting_guild_outfitter", "parent": "crafting", "trainer": "trainer_craftingguild_quartermaster",
        "name": "Outfitter",
        "desc": "An Outfitter can kit out a whole crew: armor and weapons, droids and starships, food and clothing, homes "
                "and storefronts. The Outfitter learns the first ranks of eight trades, joined into four disciplines.",
        "novice": ("Novice Outfitter",
                   "A Novice Outfitter takes up eight trades at once: architect, armorsmith, weaponsmith, shipwright, droid "
                   "engineer, chef, tailor and merchant."),
        "master": ("Master Outfitter",
                   "A Master Outfitter can kit out a crew from boots to starship. The Guild Elders will now train them."),
        "xp": (33000, [38500, 44000, 49500, 55000], 60500),
    },
    {
        "key": "crafting_guild_alltrades", "parent": "crafting", "trainer": "trainer_craftingguild_elder",
        "name": "Master of All Trades",
        "desc": "The last road of the Crafting Guild. A Guild Elder carries the eight trades of the Outfitter to their "
                "highest ranks and takes up the mastery of each, until nothing in the galaxy is beyond their bench.",
        "novice": ("Guild Elder",
                   "Guild Elders sit on the Crafting Guild's council. They begin the final work: carrying all eight trades "
                   "to mastery."),
        "master": ("Master Jack of All Trades",
                   "A Master Jack of All Trades holds the mastery of architect, armorsmith, weaponsmith, shipwright, droid "
                   "engineer, chef, tailor and merchant. There is nothing left to learn, only to make."),
        "xp": (66000, [71500, 77000, 82500, 88000], 93500),
    },
]


def split_list(s):
    return [x for x in s.split(",") if x]


def parse_mods(s):
    out = OrderedDict()
    for kv in split_list(s):
        if "=" not in kv:
            continue
        k, v = kv.rsplit("=", 1)
        out[k] = out.get(k, 0) + int(v)
    return out


class Builder:
    def __init__(self, table):
        self.t = table
        self.cols = table.cols
        self.rows = {r[0]: dict(zip(table.cols, r)) for r in table.rows}
        self.new = []          # generated rows (dicts), in order
        self.strings = {"skl_n": {}, "skl_d": {}, "skl_t": {}}
        self.equiv = OrderedDict()   # stock skill -> guild box
        self.granted_cmds = set()
        self.granted_schematics = set()
        self.total_mods = defaultdict(int)
        self.caps = self.trio_caps()
        self.trainers = OrderedDict()

    def trio_caps(self):
        """Per skill mod, the most three mastered professions can give (the balance cap for the whole guild)."""
        roots = [n for n, d in self.rows.items() if d["IS_PROFESSION"] == 1 and not any(k in n for k in ("jedi", "force", "guild"))]
        per = {}
        for r in roots:
            tot = defaultdict(int)
            for n, d in self.rows.items():
                if n.startswith(r + "_") and d["IS_PROFESSION"] == 0:
                    for k, v in parse_mods(d["SKILL_MODS"]).items():
                        tot[k] += v
            per[r] = tot
        caps = defaultdict(int)
        for k in {k for tot in per.values() for k in tot}:
            caps[k] = sum(sorted((tot.get(k, 0) for tot in per.values()), reverse=True)[:3])
        return caps

    def merge(self, sources):
        """Commands, schematic groups and capped skill mods of the stock boxes in sources."""
        cmds, schem, mods = [], [], OrderedDict()
        for s in sources:
            d = self.rows[s]
            for c in split_list(d["COMMANDS"]):
                if c not in cmds:
                    cmds.append(c)
            for g in split_list(d["SCHEMATICS_GRANTED"]):
                if g in self.granted_schematics:
                    continue   # SchematicMap::removeSchematics is not reference counted: grant each group from one box only
                self.granted_schematics.add(g)
                schem.append(g)
            if d["SCHEMATICS_REVOKED"]:
                raise SystemExit("source box %s revokes schematics; not supported" % s)
            for k, v in parse_mods(d["SKILL_MODS"]).items():
                mods[k] = mods.get(k, 0) + v
        for k in list(mods):
            room = self.caps[k] - self.total_mods[k]
            mods[k] = max(0, min(mods[k], room))
            self.total_mods[k] += mods[k]
            if mods[k] == 0:
                del mods[k]
        return cmds, schem, mods

    def add(self, name, parent, *, profession=False, title=False, required=(), points=0, xp=0, sources=(),
            preclusion=(), display=None, desc=None, title_text=None):
        row = {c: self.rows["crafting_artisan_novice"][c] for c in self.cols}
        cmds, schem, mods = self.merge(sources) if sources else ([], [], {})
        row.update({
            "NAME": name, "PARENT": parent, "GRAPH_TYPE": 4, "GOD_ONLY": 0, "IS_TITLE": 1 if title else 0,
            "IS_PROFESSION": 1 if profession else 0, "IS_HIDDEN": 0, "MONEY_REQUIRED": 0, "POINTS_REQUIRED": points,
            "SKILLS_REQUIRED_COUNT": 0, "SKILLS_REQUIRED": ",".join(required), "PRECLUSION_SKILLS": ",".join(preclusion),
            "XP_TYPE": "" if profession else XP_TYPE, "XP_COST": xp, "XP_CAP": 0 if profession else XP_LIMIT,
            "MISSIONS_REQUIRED": "", "APPRENTICESHIPS_REQUIRED": 0, "STATS_REQUIRED": "", "SPECIES_REQUIRED": "",
            "JEDI_STATE_REQUIRED": 0, "SKILL_ABILITY": "", "COMMANDS": ",".join(cmds),
            "SKILL_MODS": ",".join("%s=%d" % kv for kv in mods.items()), "SCHEMATICS_GRANTED": ",".join(schem),
            "SCHEMATICS_REVOKED": "", "SEARCHABLE": 1, "ENDER": 0,
        })
        assert name not in self.rows, name
        self.rows[name] = row
        self.new.append(row)
        for s in sources:
            self.equiv[s] = name
        if display:
            self.strings["skl_n"][name] = display
        if desc:
            self.strings["skl_d"][name] = desc
        if title_text:
            self.strings["skl_t"][name] = title_text
        return name

    def build(self):
        for ti, tier in enumerate(TIERS):
            key = tier["key"]
            nov_xp, row_xp, master_xp = tier["xp"]
            self.add(key, tier["parent"], profession=True, display=tier["name"], desc=tier["desc"], title_text=tier["name"])

            novice = key + "_novice"
            if ti == 0:
                self.add(novice, key, title=True, points=250, xp=nov_xp, sources=["crafting_artisan_novice"],
                         preclusion=[GREY_JEDI_NOVICE], display=tier["novice"][0], desc=tier["novice"][1],
                         title_text=tier["novice"][0])
            elif ti == 1:
                self.add(novice, key, title=True, required=[TIERS[0]["key"] + "_master"], xp=nov_xp,
                         sources=["crafting_%s_novice" % p for p in CRAFTERS], display=tier["novice"][0],
                         desc=tier["novice"][1], title_text=tier["novice"][0])
            else:
                self.add(novice, key, title=True, required=[TIERS[1]["key"] + "_master"], xp=nov_xp,
                         display=tier["novice"][0], desc=tier["novice"][1], title_text=tier["novice"][0])

            boxes = [novice]
            caps = []
            trees = TIER1_TREES if ti == 0 else PAIRED_TREES
            for tree in trees:
                prev = novice
                for r in range(4):
                    name = "%s_%s_%02d" % (key, tree[0], r + 1)
                    numeral = ROMAN[r + (4 if ti == 2 else 0)]
                    if ti == 0:
                        sub = tree[3][r]
                        sources = ["crafting_artisan_%s_%02d" % (tree[2], r + 1)]
                        desc = "%s %s: %s. %s" % (tree[1], numeral, sub, tree[4])
                    else:
                        sub = (TIER2_NAMES if ti == 1 else TIER3_NAMES)[tree[0]][r]
                        (pa, ta), (pb, tb) = tree[2], tree[3]
                        half = r % 2
                        rank = (r // 2) + (1 if ti == 1 else 3)
                        picks_a, picks_b = ta[half * 2:half * 2 + 2], tb[half * 2:half * 2 + 2]
                        sources = ["crafting_%s_%s_%02d" % (pa, x, rank) for x in picks_a] + \
                                  ["crafting_%s_%s_%02d" % (pb, x, rank) for x in picks_b]
                        desc = "%s %s: %s. Teaches the %s's %s and %s skills and the %s's %s and %s skills, rank %d. %s" % (
                            tree[1], numeral, sub, NICE[pa], picks_a[0], picks_a[1], NICE[pb], picks_b[0], picks_b[1],
                            rank, tree[4])
                    for s in sources:
                        if s not in self.rows:
                            raise SystemExit("missing source box " + s)
                    cap = r == 3
                    self.add(name, key if r == 0 else prev, title=cap, required=[prev], xp=row_xp[r], sources=sources,
                             display="%s %s: %s" % (tree[1], numeral, sub), desc=desc, title_text=sub if cap else None)
                    boxes.append(name)
                    prev = name
                caps.append(prev)

            master = key + "_master"
            if ti == 0:
                msrc = ["crafting_artisan_master"]
            elif ti == 1:
                msrc = []
            else:
                msrc = ["crafting_%s_master" % p for p in CRAFTERS]
            self.add(master, key, title=True, required=caps, xp=master_xp, sources=msrc, display=tier["master"][0],
                     desc=tier["master"][1], title_text=tier["master"][0])
            boxes.append(master)
            self.trainers[tier["trainer"]] = boxes

        self.front_load_tier1()
        self.set_credits()

        # Grey Jedi and the Jack of All Trades exclude each other, both ways.
        gj = self.rows[GREY_JEDI_NOVICE]
        pre = split_list(gj["PRECLUSION_SKILLS"])
        if TIERS[0]["key"] + "_novice" not in pre:
            pre.append(TIERS[0]["key"] + "_novice")
        gj["PRECLUSION_SKILLS"] = ",".join(pre)

    def set_credits(self):
        """Trainer credit cost (table value; trainers charge 75% of it): the elite ladder (novice 5,000, boxes
        6,000-9,000, master 10,000) times 1 / 2 / 3 for Jack of All Trades / Outfitter / Master of All Trades."""
        for ti, tier in enumerate(TIERS):
            mult = ti + 1
            for row in self.new:
                name = row["NAME"]
                if row["IS_PROFESSION"] or not name.startswith(tier["key"] + "_"):
                    continue
                if name.endswith("_novice"):
                    row["MONEY_REQUIRED"] = CREDITS_NOVICE * mult
                elif name.endswith("_master"):
                    row["MONEY_REQUIRED"] = CREDITS_MASTER * mult
                else:
                    rank = int(name.rsplit("_", 1)[1])
                    row["MONEY_REQUIRED"] = (CREDITS_BOX_BASE + 1000 * rank) * mult

    def front_load_tier1(self):
        """Tier I skill mods listed in FRONT_LOADED_MODS all go into Novice Jack of All Trades, so a new member can use
        them right away (the total is unchanged, only where it is granted)."""
        novice = self.rows[TIERS[0]["key"] + "_novice"]
        tier1 = [r for r in self.new if r["NAME"].startswith(TIERS[0]["key"] + "_") and r is not novice]
        for mod in FRONT_LOADED_MODS:
            moved = 0
            for row in tier1:
                mods = parse_mods(row["SKILL_MODS"])
                moved += mods.pop(mod, 0)
                row["SKILL_MODS"] = ",".join("%s=%d" % kv for kv in mods.items())
            nov = parse_mods(novice["SKILL_MODS"])
            nov[mod] = nov.get(mod, 0) + moved
            novice["SKILL_MODS"] = ",".join("%s=%d" % kv for kv in nov.items())

    def check(self):
        """Every stock crafting box of the nine source professions must land in exactly one guild box."""
        expect = [n for n in self.rows if any(n.startswith("crafting_%s_" % p) for p in CRAFTERS + ["artisan"])
                  and self.rows[n]["IS_PROFESSION"] == 0 and not n.startswith("crafting_guild")]
        missing = [n for n in expect if n not in self.equiv]
        if missing:
            raise SystemExit("stock boxes not covered: %s" % missing)
        for k, v in self.total_mods.items():
            assert v <= self.caps[k], (k, v)
        print("covered %d stock boxes with %d guild rows" % (len(self.equiv), len(self.new)))


# ------------------------------------------------------------------ output --

def write(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    mode = "wb" if isinstance(data, bytes) else "w"
    with open(path, mode) as f:
        f.write(data)


def client_effective(client_dir, name):
    """The copy of name the game client currently loads (highest search priority), ignoring holocron3."""
    cfg = open(os.path.join(client_dir, "swgemu_live.cfg")).read()
    prio = {t: int(n) for n, t in re.findall(r"searchTree_00_(\d+)=(\S+\.tre)", cfg) if t != "holocron3.tre"}
    for tre in sorted(prio, key=lambda t: -prio[t]):
        path = os.path.join(client_dir, tre)
        if not os.path.exists(path):
            continue
        for r in T.open_tre(path):
            if r.name == name:
                tmp = os.path.join(STAGE, ".tmp_extract")
                T.extract(path, r, tmp)
                data = open(tmp, "rb").read()
                os.remove(tmp)
                return data
    return None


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


def build_strings(client_dir, b):
    for table, entries in list(b.strings.items()) + [("exp_n", {XP_TYPE: XP_NAME})]:
        name = "string/en/%s.stf" % table
        ours = open(os.path.join(SRC, name), "rb").read() if os.path.exists(os.path.join(SRC, name)) else None
        client = client_effective(client_dir, name)
        base = client or ours
        if client is not None and ours is not None:
            base, _ = B.stf_merge(client, ours)   # keys only the server copy has are kept too
        write(os.path.join(STAGE, name), stf_with(base, entries))
        print("wrote %s (+%d keys)" % (name, len(entries)))


def build_xp_limits():
    t = ST.Table(open(os.path.join(SRC, "datatables/skill/xp_limits.iff"), "rb").read())
    t.rows = [r for r in t.rows if r[0] != XP_TYPE] + [[XP_TYPE, XP_LIMIT]]
    write(os.path.join(STAGE, "datatables/skill/xp_limits.iff"), t.serialize())


def build_cpp(b):
    lines = [
        "/*",
        " * CraftersGuildSkills.h",
        " *",
        " * GENERATED by tools/crafters_guild.py - do not edit. Maps each stock crafting skill box to the",
        " * Crafting Guild box that teaches the same schematics, commands and skill mods.",
        " */",
        "",
        "#ifndef CRAFTERSGUILDSKILLS_H_",
        "#define CRAFTERSGUILDSKILLS_H_",
        "",
        "namespace CraftersGuild {",
        "",
        "\tstruct SkillEquivalent {",
        "\t\tconst char* stockSkill;",
        "\t\tconst char* guildSkill;",
        "\t};",
        "",
        "\tstatic const SkillEquivalent skillEquivalents[] = {",
    ]
    lines += ['\t\t{"%s", "%s"},' % kv for kv in b.equiv.items()]
    lines += ["\t};", "", "\tstatic const int skillEquivalentCount = %d;" % len(b.equiv), "}", "", "#endif /* CRAFTERSGUILDSKILLS_H_ */", ""]
    write(CPP_TABLE, "\n".join(lines))


def build_lua(b):
    out = ["-- GENERATED by tools/crafters_guild.py - do not edit. Skills taught by the Crafting Guild trainers.", ""]
    # Display names, so trainer dialogue never depends on the server's string database being up to date.
    out.append("CraftersGuildSkillNames = {")
    out += ['\t%s = "%s",' % (k, v) for k, v in b.strings["skl_n"].items()]
    out.append("}")
    out.append("")
    for trainer, boxes in b.trainers.items():
        out.append("trainerSkills.%s = {" % trainer)
        out += ['\t"%s",' % s for s in boxes]
        out.append("}")
        out.append("")
    write(LUA_TABLE, "\n".join(out))


def main():
    if len(sys.argv) not in (2, 3) or sys.argv[1] != "build":
        print(__doc__)
        sys.exit(2)
    client_dir = sys.argv[2] if len(sys.argv) == 3 else DEFAULT_CLIENT

    table = ST.Table(open(os.path.join(SRC, "datatables/skill/skills.iff"), "rb").read())
    table.rows = [r for r in table.rows if not r[0].startswith("crafting_guild")]
    b = Builder(table)
    b.build()
    b.check()

    # The client lays a profession out by row order, like the stock tables: profession, novice, master, then the trees.
    def order(row):
        name = row["NAME"]
        tier = next(i for i, t in enumerate(TIERS) if name == t["key"] or name.startswith(t["key"] + "_"))
        rank = 0 if row["IS_PROFESSION"] else 1 if name.endswith("_novice") else 2 if name.endswith("_master") else 3
        return (tier, rank)

    new_rows = sorted(b.new, key=order)   # stable: trees keep their own order
    table.rows = [[b.rows[r[0]][c] for c in table.cols] for r in table.rows] + [[row[c] for c in table.cols] for row in new_rows]
    write(os.path.join(STAGE, "datatables/skill/skills.iff"), table.serialize())
    build_xp_limits()
    build_strings(client_dir, b)
    build_cpp(b)
    build_lua(b)

    os.makedirs(os.path.dirname(OUT_TRE), exist_ok=True)
    n, size = T.build_tre(T.collect_from_dir(STAGE), OUT_TRE)
    print("wrote %s: %d records, %d bytes" % (OUT_TRE, n, size))


if __name__ == "__main__":
    main()
