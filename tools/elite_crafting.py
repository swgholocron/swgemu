#!/usr/bin/env python3
"""Makes the ported Bloodfin elite armor and wearable schematics learnable and craftable.

The boss loot groups eliteArmorSchematics and eliteWearableMisc used to drop raw draft schematics that had no recipe
and could not be learned. This script turns every one of those drops into a learnable loot schematic and gives each
schematic a working recipe:

  armor pieces  Master Armorsmith (or Master Jack of All Trades), recipe and stats copied from the stock Composite piece
                for the same slot (bicep, bracer, boots, chest plate, gloves, helmet, leggings)
  belts         Master Armorsmith, recipe and item copied from the stock Padded Armor Belt
  wearables     Master Tailor (or Master Jack of All Trades), recipe and item copied from the stock Military Travel Pack
                (backpacks, capes, robes, packs, pouches)

Learning a schematic gives a random 5-25 crafts (LootSchematicTemplate targetUseCountMin/Max).
The crafted items get their own server templates (object/tangible/wearables/elite_crafted/...) that keep the elite
look (client template) with the stock item's stats, so items that other loot drops directly are left unchanged.

  elite_crafting.py build     regenerate everything below from the current scripts and client archives

Writes:
  custom_scripts/object/draft_schematic/armor_elite/<name>.lua   the recipes (overwritten)
  custom_scripts/object/elite_crafting/                          crafted item and loot schematic templates
  custom_scripts/managers/crafting/schematics.lua                registers the schematics with the server
  the loot item files of the elite_arm_* entries                 point at the loot schematics
"""
import glob
import os
import re
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_client_tre as B
import tre_tool as T

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPTS = os.path.join(ROOT, "MMOCoreORB/bin/scripts")
CUSTOM = os.path.join(SCRIPTS, "custom_scripts")
CLIENT = os.path.expanduser("~/Games/SWGemu/SWGEmu")
OUT_DIR = os.path.join(CUSTOM, "object/elite_crafting")
DRAFT_DIR = os.path.join(CUSTOM, "object/draft_schematic/armor_elite")
SCHEMATIC_LIST = os.path.join(CUSTOM, "managers/crafting/schematics.lua")

USES_MIN, USES_MAX = 5, 25
ARMOR_SKILL = "crafting_armorsmith_master"     # Master Jack of All Trades qualifies through CraftersGuild::hasSkill
TAILOR_SKILL = "crafting_tailor_master"
DISK = "object/tangible/loot/loot_schematic/shared_generic_limited_use.iff"   # stock schematic disk, in the client CRC table

COMPOSITE = {  # slot -> (stock recipe, stock item)
    "bicep_l": ("clothing_armor_composite_bicep_l", "armor/composite/armor_composite_bicep_l"),
    "bicep_r": ("clothing_armor_composite_bicep_r", "armor/composite/armor_composite_bicep_r"),
    "bracer_l": ("clothing_armor_composite_bracer_l", "armor/composite/armor_composite_bracer_l"),
    "bracer_r": ("clothing_armor_composite_bracer_r", "armor/composite/armor_composite_bracer_r"),
    "boots": ("clothing_armor_composite_boots", "armor/composite/armor_composite_boots"),
    "chest_plate": ("clothing_armor_composite_chest", "armor/composite/armor_composite_chest_plate"),
    "gloves": ("clothing_armor_composite_gloves", "armor/composite/armor_composite_gloves"),
    "helmet": ("clothing_armor_composite_helmet", "armor/composite/armor_composite_helmet"),
    "leggings": ("clothing_armor_composite_leggings", "armor/composite/armor_composite_leggings"),
    "belt": ("clothing_armor_padded_belt", "armor/padded/armor_padded_s01_belt"),
}
WEARABLE = ("clothing_backpack_field_03", "backpack/backpack_s03")
ARMOR_SLOTS = ["bicep_l", "bicep_r", "bracer_l", "bracer_r", "chest_plate", "boots", "gloves", "helmet", "leggings", "belt"]


def read(path):
    with open(path) as f:
        return f.read()


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)


def lua_files(*dirs):
    out = []
    for d in dirs:
        out += glob.glob(os.path.join(d, "**/*.lua"), recursive=True)
    return out


class Client:
    """The game client's archives in search priority order (the same files players have)."""

    def __init__(self):
        cfg = read(os.path.join(CLIENT, "swgemu_live.cfg"))
        order = sorted(((int(n), t) for n, t in re.findall(r"searchTree_00_(\d+)=(\S+\.tre)", cfg)), reverse=True)
        self.index = {}
        for _, tre in order:
            path = os.path.join(CLIENT, tre)
            if not os.path.exists(path):
                continue
            try:
                for rec in T.open_tre(path):
                    self.index.setdefault(rec.name, (path, rec))
            except Exception:
                continue

    def get(self, name):
        if name not in self.index:
            return None
        path, rec = self.index[name]
        tmp = tempfile.mktemp()
        T.extract(path, rec, tmp)
        data = open(tmp, "rb").read()
        os.remove(tmp)
        return data

    def crc_names(self):
        return {x.decode() for x in B.crc_names(self.get("misc/object_template_crc_string_table.iff"))}

    def name_of(self, template):
        """The name players see: the objectName string the client template points at, if it has one."""
        data = self.get(template) or b""
        m = re.search(rb"objectName\x00\x01\x01([a-z_0-9]+)\x00\x01([a-z_0-9]+)\x00", data)
        if m:
            stf = self.get("string/en/%s.stf" % m.group(1).decode())
            if stf:
                return B.stf_map(stf).get(m.group(2).decode())
        return None


def fallback_name(key):
    """A readable name for client templates that have no objectName string."""
    words = [w for w in key.split("_") if w not in ("wearable", "clothing", "armor", "s01", "s02")]
    side = {"l": "(Left)", "r": "(Right)"}
    words = [side.get(w, w.upper() if w in ("c3po", "r2") else w.capitalize()) for w in words]
    if "Backpack" in words:
        words.remove("Backpack")
        words.append("Backpack")
    return " ".join(words)


def template_body(path):
    """The fields of a stock server template (everything between "= parent:new {" and its closing brace)."""
    text = read(path)
    m = re.search(r"^\w+\s*=\s*\w+:new\s*\{[ \t]*\n?(.*?)^\}", text, re.S | re.M)
    if not m:
        raise SystemExit("no template body in " + path)
    body = m.group(1).rstrip()
    return body if body.startswith("\t") else "\t" + body


def recipe_fields(path):
    body = template_body(path)
    fields = {}
    for key in ("craftingToolTab", "complexity", "size", "xpType", "xp", "assemblySkill", "experimentingSkill",
                "customizationSkill", "ingredientTemplateNames", "ingredientTitleNames", "ingredientSlotType",
                "resourceTypes", "resourceQuantities", "contribution"):
        m = re.search(r"^\s*%s\s*=\s*(.+?),?\s*(--.*)?$" % key, body, re.M)
        if not m:
            raise SystemExit("recipe %s has no %s" % (path, key))
        fields[key] = m.group(1).rstrip(",")
    return fields


def scan():
    """Every elite_arm_* loot item that drops one of the ported draft schematics (or the Chiss backpack)."""
    entries = []
    for path in lua_files(os.path.join(SCRIPTS, "loot"), os.path.join(CUSTOM, "loot")):
        text = read(path)
        m = re.search(r'addLootItemTemplate\("(elite_arm_[^"]+)"', text)
        if not m:
            continue
        tpl = re.search(r'directObjectTemplate\s*=\s*"([^"]+)"', text)
        if not tpl:
            continue
        tpl = tpl.group(1)
        if tpl.startswith("object/draft_schematic/"):
            draft = tpl
        elif tpl.startswith("object/tangible/loot/loot_schematic/elite_crafted/"):
            draft = "object/draft_schematic/clothing/%s.iff" % os.path.basename(tpl)[:-len("_schematic.iff")]
        elif "ep3_chiss_poacher_backpack" in tpl:
            draft = "object/draft_schematic/clothing/ep3_chiss_poacher_backpack.iff"
        else:
            continue
        entries.append(dict(item=m.group(1), lootfile=path, draft=draft, base=os.path.basename(draft)[:-4]))
    return sorted(entries, key=lambda e: e["base"])


def main():
    if sys.argv[1:] != ["build"]:
        print(__doc__)
        sys.exit(2)

    client = Client()
    crc = client.crc_names()

    # Server template registry: path -> variable name.
    registry = {}
    for path in lua_files(os.path.join(SCRIPTS, "object"), os.path.join(CUSTOM, "object")):
        for var, p in re.findall(r'ObjectTemplates:add(?:Client)?Template\((\w+),\s*"([^"]+)"\)', read(path)):
            registry[p] = var

    entries = scan()
    stock_recipes, stock_items = {}, {}
    crafted, disks, listed = [], [], []

    for e in entries:
        base = e["base"]
        shared_draft = e["draft"].rsplit("/", 1)
        shared_draft = shared_draft[0] + "/shared_" + shared_draft[1]
        data = client.get(shared_draft)
        found = re.findall(rb"object/tangible/[a-z_/0-9]+\.iff", data or b"")
        if not found:
            raise SystemExit("no crafted template in client schematic " + shared_draft)
        crafted_client = found[0].decode()
        # The client's snowtrooper bracer schematics point at the wrong wearable (left bracer -> left bicep, right bracer -> left
        # bracer), so the left bracer looked like a second bicep. Use the matching stock snowtrooper wearable when there is one.
        own = "object/tangible/wearables/armor/snowtrooper/shared_%s.iff" % base
        if "armor_snowtrooper" in base and own in crc and crafted_client != own:
            print("note: %s crafts %s in the client schematic, using %s" % (base, crafted_client, own))
            crafted_client = own
        if crafted_client not in crc:
            raise SystemExit("crafted template not in the client CRC table: " + crafted_client)
        shared_var = registry.get(crafted_client)
        if shared_var is None:
            # No server registration for this client template yet: register one (same pattern as the elite ports).
            shared_var = "object_tangible_wearables_elite_crafted_shared_" + base
            crafted.append("%s = SharedTangibleObjectTemplate:new {\n\tclientTemplateFileName = \"%s\"\n}\n"
                           "ObjectTemplates:addClientTemplate(%s, \"object/tangible/wearables/elite_crafted/shared_%s.iff\")\n"
                           % (shared_var, crafted_client, shared_var, base))

        slot = next((s for s in ARMOR_SLOTS if s in base), None)
        if slot == "chest_plate" or (slot is None and "chest" in base):
            slot = "chest_plate"
        if slot:
            recipe_name, item_name = COMPOSITE[slot]
            skill = ARMOR_SKILL
        else:
            recipe_name, item_name = WEARABLE
            skill = TAILOR_SKILL

        if recipe_name not in stock_recipes:
            stock_recipes[recipe_name] = recipe_fields(os.path.join(SCRIPTS, "object/draft_schematic/clothing/%s.lua" % recipe_name))
        if item_name not in stock_items:
            stock_items[item_name] = template_body(os.path.join(SCRIPTS, "object/tangible/wearables/%s.lua" % item_name))

        key = os.path.basename(crafted_client)[len("shared_"):-4]
        name = client.name_of(crafted_client) or fallback_name(key)
        crafted_path = "object/tangible/wearables/elite_crafted/%s.iff" % base
        crafted_var = "object_tangible_wearables_elite_crafted_" + base
        disk_path = "object/tangible/loot/loot_schematic/elite_crafted/%s_schematic.iff" % base
        disk_var = "object_tangible_loot_loot_schematic_elite_crafted_%s_schematic" % base

        # Recipe (the ported schematic file, rewritten in place).
        r = stock_recipes[recipe_name]
        draft_var = "object_draft_schematic_clothing_" + base
        recipe = [
            "-- GENERATED by tools/elite_crafting.py - do not edit. Recipe copied from the stock %s schematic." % recipe_name,
            "",
            "%s = %s_shared:new {" % (draft_var, draft_var),
            "\ttemplateType = DRAFTSCHEMATIC,",
            '\tcustomObjectName = "%s",' % name.replace('"', ''),
        ]
        for k in ("craftingToolTab", "complexity", "size"):
            recipe.append("\t%s = %s," % (k, r[k]))
        recipe.append('\tfactoryCrateType = "object/factory/factory_crate_clothing.iff",')
        for k in ("xpType", "xp", "assemblySkill", "experimentingSkill", "customizationSkill"):
            recipe.append("\t%s = %s," % (k, r[k]))
        recipe += ["\tcustomizationOptions = {},", "\tcustomizationStringNames = {},", "\tcustomizationDefaults = {},"]
        for k in ("ingredientTemplateNames", "ingredientTitleNames", "ingredientSlotType", "resourceTypes",
                  "resourceQuantities", "contribution"):
            recipe.append("\t%s = %s," % (k, r[k]))
        recipe += ['\ttargetTemplate = "%s",' % crafted_path, "\tadditionalTemplates = {}", "}",
                   'ObjectTemplates:addTemplate(%s, "%s")' % (draft_var, e["draft"]), ""]
        write(os.path.join(DRAFT_DIR, base + ".lua"), "\n".join(recipe))

        # Crafted item: the elite look with the stock item's stats.
        body = stock_items[item_name]
        if "armor_mandalorian_" in base:
            # Mandalorian armor resists stun and lightsabers like any other damage type (lightsaber capped at 45% in ArmorObjectImplementation).
            body = re.sub(r'\n[ \t]*vulnerability = STUN \+ LIGHTSABER,', '', body)
        crafted.append("-- %s: stats from %s\n%s = %s:new {\n%s\n}\nObjectTemplates:addTemplate(%s, \"%s\")\n" % (
            name, item_name, crafted_var, shared_var, body, crafted_var, crafted_path))

        # Learnable schematic disk.
        disks.append("%s = object_tangible_loot_loot_schematic_elite_crafted_shared_disk:new {\n"
                     "\ttemplateType = LOOTSCHEMATIC,\n"
                     '\tobjectMenuComponent = "LootSchematicMenuComponent",\n'
                     '\tattributeListComponent = "LootSchematicAttributeListComponent",\n'
                     '\trequiredSkill = "%s",\n'
                     '\ttargetDraftSchematic = "%s",\n'
                     "\ttargetUseCount = %d,\n"
                     "\ttargetUseCountMin = %d,\n"
                     "\ttargetUseCountMax = %d\n"
                     "}\nObjectTemplates:addTemplate(%s, \"%s\")\n" % (
                         disk_var, skill, e["draft"], USES_MIN, USES_MIN, USES_MAX, disk_var, disk_path))
        listed.append(e["draft"])

        # Loot item: drop the disk.
        text = read(e["lootfile"])
        text = re.sub(r'customObjectName\s*=\s*"[^"]*"', 'customObjectName = "%s Schematic"' % name.replace('"', ''), text, count=1)
        text = re.sub(r'(\n\t*-- Drops the wearable itself[^\n]*)', '', text)
        text = re.sub(r'directObjectTemplate\s*=\s*"[^"]*"', 'directObjectTemplate = "%s"' % disk_path, text, count=1)
        write(e["lootfile"], text)
        e.update(name=name, skill=skill, recipe=recipe_name)

    head = "-- GENERATED by tools/elite_crafting.py - do not edit.\n\n"
    write(os.path.join(OUT_DIR, "crafted_items.lua"), head + "\n".join(crafted))
    write(os.path.join(OUT_DIR, "loot_schematics.lua"), head +
          "object_tangible_loot_loot_schematic_elite_crafted_shared_disk = SharedTangibleObjectTemplate:new {\n"
          '\tclientTemplateFileName = "%s"\n}\n'
          'ObjectTemplates:addClientTemplate(object_tangible_loot_loot_schematic_elite_crafted_shared_disk, '
          '"object/tangible/loot/loot_schematic/elite_crafted/shared_disk.iff")\n\n' % DISK + "\n".join(disks))
    write(os.path.join(OUT_DIR, "serverobjects.lua"), head +
          'includeFile("../custom_scripts/object/elite_crafting/crafted_items.lua")\n'
          'includeFile("../custom_scripts/object/elite_crafting/loot_schematics.lua")\n')
    write(SCHEMATIC_LIST, "-- Extra draft schematics for this server. Loaded after scripts/managers/crafting/schematics.lua.\n"
          "-- GENERATED by tools/elite_crafting.py (elite armor and wearable schematics) - do not edit by hand.\n"
          "schematics = {\n" + "".join('\t{path="%s"},\n' % p for p in listed) + "}\n")

    armor = sum(1 for e in entries if e["skill"] == ARMOR_SKILL)
    print("%d schematics: %d Armorsmith, %d Tailor" % (len(entries), armor, len(entries) - armor))
    for e in entries[:5] + entries[-3:]:
        print("  %-48s %-34s %s" % (e["base"], e["name"], e["recipe"]))


if __name__ == "__main__":
    main()
