#!/usr/bin/env python3
"""Builds the name lists for the holocron's Name the blade option.

  holocron_blade_names.py      write MMOCoreORB/src/server/zone/objects/player/HolocronNames.h (the server's lists)
                               and Logs/holocron_blade_names.txt (the same lists, for reading)

A Jedi Holocron names the blade through a fallen Jedi Master (MASTERS) with a Jedi lightsaber name; a Sith Holocron
through a Sith Lord or Dark Jedi (SITH) with a Sith lightsaber name. 1000 blade names each, built below from the word
lists. The display holocron uses the same Master/Sith lists. Same seed every run, so rebuilding gives the same lists.
Edit the word lists, not the header.
"""
import os
import random

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HEADER = os.path.join(ROOT, "MMOCoreORB/src/server/zone/objects/player/HolocronNames.h")
TEXT = os.path.join(ROOT, "Logs/holocron_blade_names.txt")

BLADE_COUNT = 1000
MAX_LENGTH = 40

# Jedi of the Order who died as Jedi (the Purge, the wars before it, the Old Republic).
MASTERS = [
    "Yoda", "Mace Windu", "Qui-Gon Jinn", "Obi-Wan Kenobi", "Plo Koon", "Ki-Adi-Mundi", "Kit Fisto", "Saesee Tiin",
    "Agen Kolar", "Shaak Ti", "Aayla Secura", "Luminara Unduli", "Stass Allie", "Adi Gallia", "Even Piell",
    "Eeth Koth", "Yaddle", "Depa Billaba", "Oppo Rancisis", "Coleman Trebor", "Yarael Poof", "Sifo-Dyas",
    "Jocasta Nu", "Cin Drallig", "Tera Sinube", "Bultar Swan", "Kirak Infil'a", "Ima-Gun Di", "Nahdar Vebb",
    "Tiplar", "Tiplee", "Micah Giiett", "Pablo-Jill", "Roth-Del Masona", "Rahm Kota", "Kanan Jarrus",
    "Jaro Tapal", "Eno Cordova", "Cere Junda", "Zatt", "Tsui Choi", "Stass Allie", "Ylenic It'kla", "Sha'a Gi",
    "Joclad Danva", "Coleman Kcaj", "Shadday Potkin", "Tarados Gon", "Jedi Master Vu", "Bolla Ropal", "Ky Narec",
    "Barriss Offee", "Ahsoka's Master Plo", "Sarrissa Jeng", "Rig Nema", "Mira Pareg", "Halsey", "Knox",
    "Femi", "Zett Jukassa", "Shia Bulq", "Nadri Arkos", "Kai Hudorra", "Tyvokka", "Thracia Cho Leem",
    "Vos Gardon", "Lorian Nod", "Dooku's Master Lene Kostana", "Kelleran Beq", "Mav Ashton", "Ord Enisence",
    "Odan-Urr", "Nomi Sunrider", "Arca Jeth", "Vodo-Siosk Baas", "Ood Bnar", "Thon", "Cay Qel-Droma",
    "Tott Doneeta", "Vrook Lamar", "Zhar Lestin", "Dorak", "Lonna Vash", "Kavar", "Zez-Kai Ell", "Vandar Tokare",
    "Kae", "Lucien Draay", "Raynar Thul", "Jolee Bindo", "Juhani", "Belaya", "Baras", "Krynda Draay",
    "Orgus Din", "Nomen Karr", "Jaric Kaedan", "Kao Cen Darach", "Dar'Nala", "Ngani Zho", "Master Yuon Par",
    "Fae Coven", "Tol Braga", "Gnost-Dural", "Satele Shan", "Bastila Shan", "Kressh the Elder", "Ikrit",
    "Vaabesh", "Cilghal's Mentor Talon", "Valenthyne Farfalla", "Kiel Charny", "Hoth of Ruusan", "Pernicar",
    "Lanoree Brock", "Dao Stryver", "Tionne Solusar", "Kam Solusar", "Streen", "Kirana Ti", "Cilghal",
    "Tresina Lobi", "Eelysa", "Daeshara'cor", "Nejaa Halcyon", "Jorus C'baoth", "Ali-Ollie Sanbar",
    "Quinlan Vos", "Bant Eerin", "Garen Muln", "Siri Tachi", "Darra Thel-Tanis", "Tahl", "Xanatos' Master",
    "Simon Tenno", "Lyn Rakish", "Rhad Tarn", "Tank Aroon", "Rayf Shaa'tal", "Kada Reed", "Fema Baab",
    "Dass Leffbruk", "Jak Kul", "Lilit Anneh", "Tarr Seirr", "Vaitken Thul", "Myrsul Marr", "Nolan Wekt",
]

# Remove the few entries above that are descriptions rather than names, and duplicates.
NOT_FALLEN = {"Barriss Offee", "Lucien Draay", "Raynar Thul", "Cilghal", "Kam Solusar", "Tionne Solusar", "Streen",
              "Kirana Ti", "Femi", "Quinlan Vos"}

MASTERS = [m for m in dict.fromkeys(MASTERS) if m not in NOT_FALLEN and "'s Master" not in m and "'s Mentor" not in m and not m.startswith("Jedi Master ") and "Master Yuon" not in m and "Kressh" not in m]

VIRTUES = ["Hope", "Dawn", "Light", "Serenity", "Valor", "Mercy", "Wisdom", "Harmony", "Resolve", "Truth", "Peace",
           "Patience", "Clarity", "Honor", "Faith", "Grace", "Courage", "Balance", "Memory", "Remembrance", "Silence",
           "Stillness", "Radiance", "Devotion", "Sacrifice", "Defiance", "Justice", "Unity", "Compassion", "Solace"]

PLACES = ["Ossus", "Tython", "Coruscant", "Ilum", "Dantooine", "Jedha", "Lothal", "Kashyyyk", "Yavin", "Dagobah",
          "Ahch-To", "Ord Mantell", "Christophsis", "Felucia", "Mygeeto", "Saleucami", "Geonosis", "Kamino", "Umbara",
          "Ryloth", "Naboo", "Alderaan", "Corellia", "Mon Cala", "Taris", "Malachor", "Katarr", "Dathomir", "Ruusan",
          "Voss", "Tatooine", "Endor", "Bogden", "Ansion", "Bespin", "Rhen Var", "Dorin", "Shili", "Glee Anselm"]

ADJECTIVES = ["Silent", "Last", "Eternal", "Fallen", "Burning", "Quiet", "Shattered", "Unbroken", "Wandering", "Hidden",
              "Patient", "Lonely", "Faithful", "Fading", "Rising", "Starlit", "Sunlit", "Ashen", "Gilded", "Forgotten",
              "Distant", "Undying", "Steadfast", "Vigilant", "Humble", "Lost", "Waking", "Gentle", "Final", "Sworn"]

NOUNS = ["Ember", "Vigil", "Star", "Promise", "Oath", "Flame", "Song", "Lantern", "Guardian", "Sentinel", "Beacon",
         "Path", "Echo", "Whisper", "Tide", "Storm", "Horizon", "Covenant", "Pilgrim", "Wanderer", "Spark", "Shield",
         "Prayer", "Comet", "Dream", "Witness", "Keeper", "Light", "Answer", "Heart"]

PREFIXES = ["Dawn", "Star", "Sun", "Moon", "Storm", "Dusk", "Kyber", "Ember", "Frost", "Sky", "Night", "Hope", "Soul",
            "Spirit", "Ash", "Crystal", "Gale", "Tide", "Truth", "Peace"]

SUFFIXES = ["breaker", "fall", "warden", "song", "keeper", "singer", "caller", "bringer", "edge", "shard", "fire",
            "light", "ward", "guard", "strider", "seeker", "born", "heart", "flame", "rise"]

ORDER_TITLES = ["Temple", "Order", "Council", "Archive", "Enclave", "Padawan", "Knight", "Master", "Initiate",
                "Pilgrim", "Watchman", "Healer", "Consular", "Guardian", "Sentinel"]



# Sith Lords and Dark Jedi, for the Sith Holocron.
SITH = [
    "Darth Bane", "Darth Zannah", "Darth Cognus", "Darth Millennial", "Darth Plagueis", "Darth Tenebrous",
    "Darth Sidious", "Darth Maul", "Darth Tyranus", "Darth Vader", "Darth Revan", "Darth Malak", "Darth Nihilus",
    "Darth Sion", "Darth Traya", "Darth Bandon", "Darth Desolous", "Darth Andeddu", "Darth Ruin", "Darth Rivan",
    "Darth Gravid", "Darth Vectivus", "Darth Noctyss", "Darth Nyriss", "Darth Baras", "Darth Marr", "Darth Zash",
    "Darth Thanaton", "Darth Angral", "Darth Jadus", "Darth Mekhis", "Darth Arctis", "Darth Hadra", "Darth Malgus",
    "Darth Vitiate", "Darth Krayt", "Darth Wyyrlok", "Darth Nihl", "Darth Talon", "Darth Stryfe", "Darth Caedus",
    "Darth Ramage", "Darth Scabrous", "Darth Venamis", "Darth Sanguis", "Darth Kruhl", "Darth Drear",
    "Darth Phobos", "Darth Rictus", "Darth Vowrawn", "Darth Ravage", "Darth Acina", "Darth Mortis", "Darth Gean",
    "Darth Chratis", "Darth Ekkage", "Darth Vengean", "Darth Nox", "Darth Imperius", "Darth Lachris",
    "Exar Kun", "Freedon Nadd", "Ajunta Pall", "Marka Ragnos", "Naga Sadow", "Ludo Kressh", "Tulak Hord",
    "XoXaan", "Dreypa", "Karness Muur", "Simus", "Lord Kaan", "Lord Qordis", "Lord Kopecz", "Lord Scourge",
    "Lord Kallig", "Lord Praven", "Lord Cytharat", "Lord Hayze", "Darth Desolous", "Asajj Ventress",
    "Savage Opress", "Jerec", "Sariss", "Maw", "Gorc", "Pic", "Yun", "Boc", "Desann", "Tavion Axmis",
    "Kueller", "Lumiya", "Alema Rar", "Vergere", "Ulic Qel-Droma", "Satal Keto", "Aleema Keto", "Haazen",
    "Belia Darzu", "Kas'im", "Ylenic It'kla", "Valeria Darzu", "Sora Bulq", "Pong Krell", "Komari Vosa",
    "Joruus C'baoth", "Lady Lumiya", "Akku Seii", "Jacen Solo", "Lord Malefic", "Lord Vexis", "Lord Ruinous",
]

SITH = list(dict.fromkeys(m for m in SITH if m not in {"Ylenic It'kla", "Jacen Solo", "Vergere", "Lady Lumiya"}))

VICES = ["Malice", "Wrath", "Ruin", "Dominion", "Hatred", "Vengeance", "Torment", "Shadow", "Despair", "Agony",
         "Dread", "Venom", "Blight", "Fury", "Spite", "Conquest", "Tyranny", "Sorrow", "Betrayal", "Ambition",
         "Hunger", "Rage", "Terror", "Cruelty", "Defiance", "Envy", "Pride", "Contempt", "Oblivion", "Wickedness"]

SITH_PLACES = ["Korriban", "Moraband", "Ziost", "Dromund Kaas", "Malachor", "Exegol", "Mustafar", "Byss", "Kesh",
               "Ashas Ree", "Rhelg", "Lehon", "Nathema", "Tund", "Yavin", "Ruusan", "Kaas City", "Umbara",
               "Dathomir", "Vjun", "Ossus", "Telos", "Taris", "Feriae", "Thule", "Jaguada", "Kintan", "Odacer-Faustin",
               "Khar Shian", "Rakata Prime", "Lianna", "Belsavis", "Quesh", "Voss", "Ilum", "Coruscant", "Kalsunor",
               "Dxun", "Onderon"]

SITH_ADJECTIVES = ["Bitter", "Black", "Blood", "Cruel", "Crimson", "Cursed", "Dark", "Dread", "Endless", "Grim",
                   "Hollow", "Hungry", "Iron", "Merciless", "Red", "Restless", "Ruined", "Scarlet", "Severed",
                   "Shrouded", "Silent", "Venomous", "Vicious", "Wicked", "Withered", "Burning", "Broken", "Twisted",
                   "Forsaken", "Unbound"]

SITH_NOUNS = ["Fang", "Talon", "Thorn", "Scar", "Shroud", "Eclipse", "Inferno", "Throne", "Crown", "Oath", "Curse",
              "Sigil", "Ember", "Tempest", "Reaper", "Tyrant", "Wraith", "Specter", "Executioner", "Judgment",
              "Ruin", "Edict", "Covenant", "Requiem", "Abyss", "Hunger", "Storm", "Verdict", "Omen", "Will"]

SITH_PREFIXES = ["Blood", "Doom", "Death", "Night", "Shadow", "Soul", "Grim", "Hate", "Bone", "Ash", "Dread",
                 "Void", "Storm", "Ruin", "Venom", "Plague", "Black", "Wrath", "Fell", "Gloom"]

SITH_SUFFIXES = ["fang", "bringer", "reaver", "render", "fall", "edge", "thorn", "scar", "shard", "fire", "taker",
                 "caller", "bane", "rend", "brand", "spike", "maw", "blight", "hunger", "storm"]

SITH_TITLES = ["Emperor", "Inquisitor", "Acolyte", "Apprentice", "Lord", "Marauder", "Assassin", "Warrior",
               "Sorcerer", "Overseer", "Executioner", "Tyrant", "Conqueror", "Dark Council", "Brotherhood"]


def candidates(virtues, places, adjectives, nouns, prefixes, suffixes, titles):
    names = set()

    for v in virtues:
        for p in places:
            names.add("%s of %s" % (v, p))

    for a in adjectives:
        for n in nouns:
            if a.lower() != n.lower():
                names.add("The %s %s" % (a, n))

    for p in prefixes:
        for s in suffixes:
            if p.lower() == s or s.startswith(p.lower()[:3]) or p.lower().endswith(s[:3]):
                continue
            names.add(p + s)

    for t in titles:
        for v in virtues:
            names.add("%s's %s" % (t, v))

    for a in adjectives:
        for t in titles:
            names.add("Blade of the %s %s" % (a, t))

    return sorted(n for n in names if len(n) <= MAX_LENGTH)


def blade_names(pool, seed):
    rng = random.Random(seed)
    rng.shuffle(pool)

    # Spread the patterns out so the 1000 picked are not all one kind.
    kinds = {"of": [], "the": [], "compound": [], "possessive": [], "blade": []}

    for n in pool:
        if n.startswith("Blade of the "):
            kinds["blade"].append(n)
        elif n.startswith("The "):
            kinds["the"].append(n)
        elif "'s " in n:
            kinds["possessive"].append(n)
        elif " of " in n:
            kinds["of"].append(n)
        else:
            kinds["compound"].append(n)

    share = {"of": 300, "the": 300, "compound": 160, "possessive": 120, "blade": 120}
    picked = []

    for kind, count in share.items():
        picked.extend(kinds[kind][:count])

    rng.shuffle(picked)
    assert len(picked) == BLADE_COUNT and len(set(picked)) == BLADE_COUNT, len(picked)

    return picked


def c_string(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def c_array(name, values):
    return ["\tconst char* const %s[] = {" % name] + ["\t\t%s," % c_string(v) for v in values] + ["\t};", ""]


def main():
    jedi_blades = blade_names(candidates(VIRTUES, PLACES, ADJECTIVES, NOUNS, PREFIXES, SUFFIXES, ORDER_TITLES), 1138)
    sith_blades = blade_names(candidates(VICES, SITH_PLACES, SITH_ADJECTIVES, SITH_NOUNS, SITH_PREFIXES, SITH_SUFFIXES,
                                         SITH_TITLES), 66)

    lines = ["/*", "\t\t\t\tCopyright <SWGEmu>", "\t\tSee file COPYING for copying conditions.*/", "",
             "// Generated by tools/holocron_blade_names.py. Edit the word lists there, not this file.", "",
             "#ifndef HOLOCRONNAMES_H_", "#define HOLOCRONNAMES_H_", "", "namespace HolocronNames {", ""]
    lines += c_array("MASTERS", MASTERS) + ["\tconst int MASTER_COUNT = %d;" % len(MASTERS), ""]
    lines += c_array("BLADES", jedi_blades) + ["\tconst int BLADE_COUNT = %d;" % len(jedi_blades), ""]
    lines += c_array("SITH", SITH) + ["\tconst int SITH_COUNT = %d;" % len(SITH), ""]
    lines += c_array("SITH_BLADES", sith_blades) + ["\tconst int SITH_BLADE_COUNT = %d;" % len(sith_blades)]
    lines += ["}", "", "#endif /* HOLOCRONNAMES_H_ */", ""]

    open(HEADER, "w").write("\n".join(lines))

    os.makedirs(os.path.dirname(TEXT), exist_ok=True)
    with open(TEXT, "w") as f:
        for title, values in (("Fallen Jedi Masters (Jedi Holocron)", MASTERS), ("Jedi lightsaber names", jedi_blades),
                              ("Sith Lords and Dark Jedi (Sith Holocron)", SITH), ("Sith lightsaber names", sith_blades)):
            f.write("%s (%d)\n\n%s\n\n" % (title, len(values), "\n".join(values)))

    print("wrote %s: %d masters, %d Jedi blade names, %d Sith, %d Sith blade names" % (
        HEADER, len(MASTERS), len(jedi_blades), len(SITH), len(sith_blades)))


if __name__ == "__main__":
    main()
