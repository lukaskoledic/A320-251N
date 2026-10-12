#!/usr/bin/env python3
"""Generate the cockpit button inventory (docs/cockpit-inventory.md + .csv).

For every manipulator (clickable hit box) in Cockpit.obj it records the
tooltip, the command or dataref it drives, where that command comes from
(XLua module, X-Plane, plugin, missing) and whether the datarefs the Lua
handler touches are used by any OBJ (i.e. whether pressing it can visibly
change something). It also lists the Lua commands no manipulator uses.

Usage:
    python3 tools/cockpit_inventory.py [--commands-txt PATH]

--commands-txt: X-Plane's Resources/plugins/Commands.txt; when given, the
built-in sim/ commands are checked for existence too.
"""

import argparse
import csv
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ACF_DIR = ROOT / "MAD_A320"
COCKPIT_OBJ = ACF_DIR / "Cockpit.obj"
SCRIPTS_DIR = ACF_DIR / "plugins" / "xlua" / "scripts"
OUT_MD = ROOT / "docs" / "cockpit-inventory.md"
OUT_CSV = ROOT / "docs" / "cockpit-inventory.csv"

MANIP_TYPES = {
    "ATTR_manip_command": "command",
    "ATTR_manip_command_knob": "knob",
    "ATTR_manip_command_switch_up_down": "switch_ud",
    "ATTR_manip_command_switch_left_right": "switch_lr",
    # X-Plane 12 variants: a single command toggled by the drag, `cursor cmd tooltip`.
    "ATTR_manip_command_switch_up_down2": "switch_ud2",
    "ATTR_manip_command_switch_left_right2": "switch_lr2",
    "ATTR_manip_drag_axis": "drag_axis",
    "ATTR_manip_toggle": "toggle",
}

# Panel tags derived from words in the command path and tooltip. First match wins.
PANEL_KEYWORDS = [
    ("MCDU 2", [r"^sim/FMS2"]),
    ("MCDU 1", [r"^sim/FMS/"]),
    ("ECAM CP", [r"/ecam/"]),
    ("ADIRS", [r"adirs", r"\bir\d", r"\badr\d"]),
    ("FLT CTL", [r"yaw_damper", r"/fcc/", r"\belac", r"\bsec\b", r"prim\d"]),
    ("FIRE", [r"fire", r"agent"]),
    ("HYD", [r"hyd", r"\bptu\b", r"ram_air_turbine", r"\brat\b"]),
    ("FUEL", [r"fuel", r"_pump_tog", r"pump_toggle", r"x_?feed", r"crossfeed"]),
    ("APU", [r"\bapu"]),
    ("ELEC", [r"electrical", r"\belec", r"generator", r"\bgen", r"batt?", r"ext_?pwr", r"gpu", r"acess", r"ac_?ess", r"bus_tie", r"idg"]),
    ("AIR COND / BLEED", [r"bleed", r"pack", r"cabin_fan", r"cargo_cond", r"hot_air", r"ram_air"]),
    ("ANTI ICE", [r"/ice/", r"wing_tai", r"\bheat", r"probe", r"window_heat", r"anti_?ice"]),
    ("LIGHTS / SIGNS", [r"(?<!f)light", r"seatbelt", r"smoking", r"dome", r"strobe", r"beacon", r"landing", r"taxi", r"flood", r"brightness", r"annun"]),
    ("DOOR", [r"cockpit_door", r"\bdoor\b"]),
    ("TRIM", [r"pitch_trim", r"rudder_trim", r"aileron_trim"]),
    ("LIVERY", [r"livery"]),
    ("FCU / EFIS", [r"^sim/autopilot", r"ils_bars", r"/autopilot/", r"efis", r"baro", r"map_", r"fdir", r"a_thr", r"\bfd\b", r"\bls\b", r"terr"]),
    ("RMP / RADIO", [r"/radios/", r"/rtp_", r"\bcom\d", r"\bnav\d", r"standy", r"standby_flip"]),
    ("ATC / XPDR", [r"transponder", r"xpdr", r"tcas"]),
    ("AUDIO", [r"/audio/"]),
    ("ENG", [r"/starters/", r"eng_mode", r"engine", r"ignit", r"master"]),
    ("GEAR / BRAKES", [r"gear", r"brake", r"autobrake", r"nwheel", r"steer", r"anti_?skid"]),
    ("FLAPS / SPEEDBRAKE", [r"flap", r"speed_?brake", r"spoiler"]),
    ("WIPERS", [r"wiper", r"rain"]),
    ("CLOCK", [r"chrono", r"clock", r"timer", r"/et_", r"date"]),
    ("GPWS", [r"gpws", r"/terr"]),
    ("OXY", [r"oxy"]),
    ("CALLS / EVAC", [r"/call/", r"evac", r"emer"]),
    ("RCDR", [r"rcdr", r"recorder", r"cvr"]),
    ("AVITAB", [r"avitab"]),
]

# Words that carry no meaning when comparing tooltips with command names.
STOP_WORDS = {
    "sim", "laminar", "a333", "a330", "a320", "cmd", "toggle", "tog", "on", "off",
    "button", "buttons", "switch", "switches", "knob", "knobs", "push", "pull", "pos",
    "mode", "the", "and", "up", "down", "dn", "left", "right", "change", "select",
    "selector", "sel", "pb", "1", "2", "3", "4", "capt", "fo", "copilot", "pilot",
}

# Common A320/X-Plane synonyms, so e.g. "AP1" matches "servos" in the tooltip check.
SYNONYMS = {
    "ap": {"servos", "autopilot"}, "glidescope": {"ils", "gs", "app"}, "glideslope": {"ils", "gs", "app"},
    "localizer": {"loc"}, "adir": {"adr", "adirs"}, "fan": {"fans"}, "fans": {"fan"},
    "stby": {"standby"}, "nosmoke": {"smoking"}, "heat": {"eai", "wai", "tai"},
}

DATAREF_RE = re.compile(r"\b((?:sim|laminar|avitab)/[A-Za-z0-9_/]+)")


def tokens(text):
    text = re.sub(r"([a-z])([A-Z])", r"\1 \2", text)
    return {t for t in re.split(r"[^A-Za-z0-9]+", text.lower()) if t and t not in STOP_WORDS}


def words_match(tooltip, targets):
    """True if any tooltip word appears in the command names (substring or synonym)."""
    tip = {re.sub(r"\d+$", "", t) or t for t in tokens(tooltip)}
    tip = {t for t in tip if len(t) >= 2}
    if not tip:
        return True
    joined = " ".join(t.split("/", 1)[-1].lower() for t in targets)
    for t in tip:
        if t in joined or any(s in joined for s in SYNONYMS.get(t, ())):
            return True
    return False


def command_stem(name):
    """laminar/A333/buttons/adirs/adr1_toggle -> 'adirs/adr1'."""
    rest = re.sub(r"^laminar/A33[03]/(buttons?|switch(es)?|knobs?|push|pull|toggle_switch)/", "", name)
    rest = re.sub(r"^laminar/A33[03]/", "", rest)
    rest = re.sub(r"_(toggle|tog|push|pos|switch|on|off|up|dn|down|left|right)$", "", rest)
    return rest.lower()


def related_obj_datarefs(name, obj_refs):
    """OBJs using a dataref whose name contains the command's stem (e.g. annun/adirs/adr1_off)."""
    stem = command_stem(name)
    if len(stem) < 4:
        return []
    return sorted({f for ref, files in obj_refs.items() if stem in ref.lower() for f in files})


def strip_lua_comments(source):
    source = re.sub(r"--\[(=*)\[.*?\]\1\]", "", source, flags=re.S)
    return re.sub(r"--[^\n]*", "", source)


def panel_tag(*texts):
    blob = " ".join(texts).lower()
    for tag, patterns in PANEL_KEYWORDS:
        if any(re.search(p.lower(), blob) for p in patterns):
            return tag
    return "?"


def area_of(x, y, z):
    if y > 0.9:
        return "1 Overhead"
    if y > 0.5:
        return "2 Glareshield (FCU/EFIS)"
    if y > 0.2:
        return "3 Main panel"
    if y > -0.2 and z > 1.5:
        return "4 Pedestal"
    return "5 Other"


# --------------------------------------------------------------------------- OBJ

def parse_cockpit_obj(path):
    """Return a list of manipulators with their position and enclosing animations."""
    vt, idx = [], []
    manips = []
    current = None
    anim_stack = []  # list of lists of datarefs, one per ANIM_begin
    for lineno, raw in enumerate(path.read_text(encoding="latin-1").splitlines(), 1):
        line = raw.rstrip("\r\n")
        parts = line.split()
        if not parts:
            continue
        key = parts[0]
        if key == "VT":
            vt.append(tuple(float(v) for v in parts[1:4]))
        elif key == "IDX10":
            idx.extend(int(v) for v in parts[1:])
        elif key == "IDX":
            idx.append(int(parts[1]))
        elif key == "ANIM_begin":
            anim_stack.append([])
        elif key == "ANIM_end":
            if anim_stack:
                anim_stack.pop()
        elif key.startswith("ANIM_") and anim_stack:
            refs = DATAREF_RE.findall(line)
            anim_stack[-1].extend(refs)
        elif key == "ATTR_manip_none":
            current = None
        elif key in MANIP_TYPES:
            fields = [f for f in line.strip().split("\t") if f != ""]
            kind = MANIP_TYPES[key]
            cursor = fields[1]
            if kind in ("command", "switch_ud2", "switch_lr2"):
                targets, tooltip = [fields[2]], "\t".join(fields[3:])
            elif kind in ("knob", "switch_ud", "switch_lr"):
                targets, tooltip = [fields[2], fields[3]], "\t".join(fields[4:])
            elif kind == "drag_axis":
                targets, tooltip = [fields[7]], "\t".join(fields[8:])
            else:  # toggle
                targets, tooltip = [fields[4]], "\t".join(fields[5:])
            current = {
                "line": lineno,
                "kind": kind,
                "cursor": cursor,
                "targets": targets,
                "tooltip": tooltip.strip(),
                "anims": sorted({r for level in anim_stack for r in level}),
                "points": [],
            }
            manips.append(current)
        elif key == "TRIS" and current is not None:
            offset, count = int(parts[1]), int(parts[2])
            current["points"].extend(vt[i] for i in idx[offset:offset + count])
    for m in manips:
        pts = m.pop("points")
        if pts:
            m["pos"] = tuple(sum(p[i] for p in pts) / len(pts) for i in range(3))
        else:
            m["pos"] = (0.0, 0.0, 0.0)
        m["area"] = area_of(*m["pos"])
    return manips


def datarefs_used_by_objs(acf_dir):
    """Map dataref name (without array index) -> set of files that display it.

    Manipulator lines are skipped: they name the commands being clicked, which
    says nothing about whether anything visibly reacts.
    """
    used = defaultdict(set)
    files = list(acf_dir.rglob("*.obj")) + [acf_dir / "A320.acf"]
    for f in files:
        for line in f.read_text(encoding="latin-1", errors="replace").splitlines():
            if line.lstrip().startswith("ATTR_manip"):
                continue
            for ref in DATAREF_RE.findall(line):
                used[ref.split("[")[0]].add(f.relative_to(acf_dir).as_posix())
    return used


# --------------------------------------------------------------------------- Lua

CMD_STATIC_RE = re.compile(
    r'(\w+)\s*=\s*create_command\(\s*"([^"]+)"\s*,\s*"([^"]*)"\s*,\s*([\w.]+)\s*\)')
CMD_DYNAMIC_RE = re.compile(
    r'create_command\(\s*"([^"]+)"\s*\.\.\s*string\.format\([^)]*\)\s*,\s*"([^"]*)"')
DREF_DEF_RE = re.compile(r'^\s*(\w+)\s*=\s*(create_dataref|find_dataref)\(\s*"([^"]+)"', re.M)
REPLACE_CMD_RE = re.compile(r'replace_command\(\s*"([^"]+)"\s*,\s*([\w.]+)\s*\)')
WRAP_CMD_RE = re.compile(r'wrap_command\(\s*"([^"]+)"\s*,\s*([\w.]+)\s*,\s*([\w.]+)\s*\)')
FIND_CMD_RE = re.compile(r'^\s*(\w+)\s*=\s*find_command\(\s*"([^"]+)"', re.M)
IDENT_RE = re.compile(r"\b[A-Za-z_]\w*\b")


def function_body(source, name):
    """Return the body of `function name(` or `name = function(` (top level, up to `end` in col 0/1)."""
    m = re.search(r"^function\s+" + re.escape(name) + r"\s*\([^)]*\)", source, re.M)
    if not m:
        return None
    end = re.search(r"^end\b", source[m.end():], re.M)
    return source[m.end(): m.end() + end.start()] if end else source[m.end():]


def handler_info(source, handlers, drefs, sim_cmds):
    """What the given handler function(s) touch: datarefs, X-Plane commands, emptiness."""
    bodies = [function_body(source, h) for h in handlers]
    touched_vars = set()
    for body in bodies:
        for ident in IDENT_RE.findall(body or ""):
            touched_vars.add(ident)
            if ident.endswith("_target"):
                touched_vars.add(ident[: -len("_target")])
    statements = [l for body in bodies for l in (body or "").splitlines()
                  if l.strip()
                  and not re.match(r"^\s*((else)?if\s+phase\s*==\s*\d\s+then|end|else)\s*$", l)]
    found = any(b is not None for b in bodies)
    return {
        "handler": ", ".join(handlers),
        "datarefs": sorted({drefs[v] for v in touched_vars if v in drefs}),
        "calls": sorted({sim_cmds[v] for v in touched_vars if v in sim_cmds}),
        "empty": found and not statements,
        "found_handler": found,
    }


def parse_lua(scripts_dir):
    commands = {}        # name -> info, commands created by the scripts
    overrides = {}       # name -> info, X-Plane commands replaced or wrapped by the scripts
    dynamic = []         # (prefix, desc, module)
    for module_dir in sorted(p for p in scripts_dir.iterdir() if p.is_dir()):
        module = module_dir.name
        source = strip_lua_comments(
            "\n".join(f.read_text(encoding="latin-1") for f in sorted(module_dir.glob("*.lua"))))
        drefs = {var: path for var, _, path in DREF_DEF_RE.findall(source)}
        sim_cmds = dict(FIND_CMD_RE.findall(source))
        for var, name, desc, handler in CMD_STATIC_RE.findall(source):
            commands[name] = {"module": module, "desc": desc,
                              **handler_info(source, [handler], drefs, sim_cmds)}
        for name, handler in REPLACE_CMD_RE.findall(source):
            overrides[name] = {"module": module, "desc": "replace_command", "kind": "felülírja",
                               **handler_info(source, [handler], drefs, sim_cmds)}
        for name, before, after in WRAP_CMD_RE.findall(source):
            overrides[name] = {"module": module, "desc": "wrap_command", "kind": "kiegészíti",
                               **handler_info(source, [before, after], drefs, sim_cmds)}
        for prefix, desc in CMD_DYNAMIC_RE.findall(source):
            dynamic.append((prefix, desc, module))
    return commands, overrides, dynamic


# --------------------------------------------------------------------------- analysis

def classify_target(target, lua_cmds, overrides, dynamic, sim_known):
    if target in lua_cmds:
        return "Lua", lua_cmds[target]["module"]
    if target in overrides:
        o = overrides[target]
        return "X-Plane + Lua", f"{o['kind']} ({o['module']})"
    for prefix, _, module in dynamic:
        if re.fullmatch(re.escape(prefix) + r"\d\d", target):
            return "Lua", module + " (dinamikus)"
    if target.startswith("sim/"):
        if sim_known is None:
            return "X-Plane", "nem ellenőrzött"
        return ("X-Plane", "") if target in sim_known else ("HIÁNYZIK", "nincs a Commands.txt-ben")
    if target.startswith("avitab/"):
        return "AviTab plugin", ""
    return "HIÁNYZIK", ""


def suggest_lua(target, lua_cmds):
    """Suggest Lua commands whose last path segment means the same as the sim/ command's."""
    want = tokens(target.split("/")[-1])
    if not want:
        return []
    hits = []
    for name in lua_cmds:
        if "/ai/" in name:
            continue
        if "/ecam/" in name:
            continue
        have = tokens(name.split("/")[-1])
        same_segment = name.split("/")[-1].lower() == target.split("/")[-1].lower()
        if same_segment or (len(want) >= 2 and len(want & have) / len(want | have) >= 0.67):
            hits.append(name)
    return sorted(hits)[:3]


def analyse(manips, lua_cmds, overrides, dynamic, obj_refs, sim_known):
    rows = []
    for n, m in enumerate(manips, 1):
        sources, notes, feedback = [], [], []
        fix = set()
        is_dataref = m["kind"] in ("drag_axis", "toggle")
        for t in m["targets"]:
            if is_dataref:
                origin = "X-Plane dataref" if t.startswith("sim/") else ("AviTab plugin" if t.startswith("avitab/") else "Lua dataref")
                sources.append(origin)
                continue
            origin, detail = classify_target(t, lua_cmds, overrides, dynamic, sim_known)
            sources.append(origin + (f": {detail}" if detail else ""))
            if origin == "HIÁNYZIK":
                notes.append(f"`{t}` parancs nem létezik")
                fix.add("Szöveg (obj): parancsnév")
            elif (origin == "Lua" and t in lua_cmds) or origin == "X-Plane + Lua":
                info = lua_cmds.get(t) or overrides[t]
                if info["empty"]:
                    notes.append(f"`{info['handler']}` handler üres")
                    fix.add("Lua: handler")
                used = sorted({f for d in info["datarefs"] for f in obj_refs.get(d.split("[")[0], ())})
                related = related_obj_datarefs(t, obj_refs)
                if info["empty"]:
                    feedback.append("nem: a handler üres")
                elif used:
                    feedback.append("igen (" + ", ".join(used) + ")")
                elif related:
                    feedback.append("valószínű, kapcsolódó dataref (" + ", ".join(related) + ")")
                elif info["calls"]:
                    feedback.append("X-Plane parancsot hív")
                elif info["datarefs"]:
                    feedback.append("nincs: a datarefjeit egy OBJ sem használja")
                    fix.add("X-Plane-ben ellenőrizni (animáció/fény hiányozhat)")
                else:
                    feedback.append("? (handler nem állít ismert datarefet)")
            elif origin == "X-Plane":
                feedback.append("X-Plane")
                alt = suggest_lua(t, lua_cmds)
                if alt:
                    notes.append("Lua megfelelő lehet: " + ", ".join(f"`{a}`" for a in alt))
                    fix.add("Szöveg (obj): Lua parancsra cserélni?")
        # tooltip vs command words
        if not is_dataref and not words_match(m["tooltip"], m["targets"]) \
                and not m["targets"][0].startswith(("sim/FMS", "sim/transponder/transponder_digit")):
            notes.append("tooltip és parancs nem egyezik")
            fix.add("Ellenőrizni")
        rows.append({
            "n": n,
            "line": m["line"],
            "area": m["area"],
            "panel": panel_tag(" ".join(m["targets"]), m["tooltip"]),
            "tooltip": m["tooltip"],
            "kind": m["kind"],
            "targets": m["targets"],
            "source": "; ".join(dict.fromkeys(sources)),
            "feedback": "; ".join(dict.fromkeys(feedback)) or ("X-Plane" if is_dataref and m["targets"][0].startswith("sim/") else ""),
            "moves_with": m["anims"],
            "notes": list(dict.fromkeys(notes)),
            "fix": sorted(fix),
            "pos": m["pos"],
        })
    return rows


def unbound_commands(lua_cmds, dynamic, manips, obj_refs):
    used = {t for m in manips for t in m["targets"]}
    used_stems = {}
    for t in used:
        used_stems.setdefault(command_stem(t), t)
    out = []
    for name, info in sorted(lua_cmds.items()):
        if name in used:
            continue
        drefs_used = sorted({f for d in info["datarefs"] for f in obj_refs.get(d.split("[")[0], ())}
                            | set(related_obj_datarefs(name, obj_refs)))
        if info["empty"]:
            status = "handler üres (ki van kommentezve vagy nincs benne logika)"
        elif "/ai/" in name:
            status = "belső (AI / quick start), nem gomb"
        elif command_stem(name) in used_stems and len(command_stem(name)) >= 4:
            status = f"ugyanez a kezelőszerv már be van kötve: `{used_stems[command_stem(name)]}`"
            drefs_used = []
        elif drefs_used:
            status = "van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender)"
        else:
            status = "nincs hozzá modell-elem"
        out.append({
            "name": name,
            "module": info["module"],
            "desc": info["desc"],
            "panel": panel_tag(name, info["desc"]),
            "status": status,
            "objs": drefs_used,
        })
    for prefix, desc, module in dynamic:
        if not any(re.fullmatch(re.escape(prefix) + r"\d\d", t) for t in used):
            out.append({"name": prefix + "NN", "module": module, "desc": desc + "NN (ciklusban létrehozva)",
                        "panel": panel_tag(prefix, desc), "status": "nincs hozzá modell-elem (nem vizsgált)", "objs": []})
    return out


# --------------------------------------------------------------------------- output

def md_escape(text):
    return text.replace("|", "\\|")


def write_markdown(rows, unbound, sim_checked):
    lines = []
    w = lines.append
    w("# Cockpit gomb-leltár")
    w("")
    w("Generálta: `tools/cockpit_inventory.py`. Ne szerkeszd kézzel, futtasd újra a szkriptet.")
    w("")
    w("Forrás: `MAD_A320/Cockpit.obj` (kattintható területek), `MAD_A320/plugins/xlua/scripts` (Lua parancsok), "
      "az összes `.obj` és az `A320.acf` (datarefek használata).")
    if not sim_checked:
        w("")
        w("> A beépített `sim/...` parancsok **nincsenek ellenőrizve**, mert hiányzik az X-Plane `Commands.txt`. "
          "Futtasd így: `python3 tools/cockpit_inventory.py --commands-txt \"<X-Plane 12>/Resources/plugins/Commands.txt\"`.")
    w("")
    w("## Összesítés")
    w("")
    by_source = defaultdict(int)
    for r in rows:
        by_source[r["source"].split(":")[0].split(";")[0]] += 1
    w(f"- Kattintható területek: **{len(rows)}**")
    for k, v in sorted(by_source.items(), key=lambda kv: -kv[1]):
        w(f"  - {k}: {v}")
    w(f"- Lua parancsok, amelyeket egyetlen gomb sem hív: **{len(unbound)}**")
    w("")
    w("**Oszlopok:**")
    w("")
    w("- *Forrás*: honnan jön a parancs (Lua modul, X-Plane beépített, plugin, vagy HIÁNYZIK). "
      "`X-Plane + Lua` = beépített parancs, amelyet egy szkript `replace_command`-dal felülír vagy "
      "`wrap_command`-dal kiegészít.")
    w("- *Visszajelzés*: a Lua handler által állított datarefet használja-e valamelyik `.obj` vagy az `.acf` "
      "(animáció, fény, kijelző). `valószínű` = nem a handler datarefje, de egy hasonló nevű (pl. `annun/...`) "
      "igen. Ez név alapú becslés, X-Plane-ben kell megerősíteni.")
    w("- *Javítás*:")
    w("  - `Szöveg (obj)`: elég a `Cockpit.obj` szöveges szerkesztése (parancsnév csere).")
    w("  - `Ellenőrizni`: a tooltip és a parancs nem illik össze, valószínűleg rossz parancs van a gombon.")
    w("  - `Lua`: a szkriptet kell módosítani.")
    w("  - `X-Plane-ben ellenőrizni`: a gomb nem mozgat semmit az OBJ-okban. Ha a modellen sincs animáció vagy "
      "lámpa, az Blender munka; ha a hatás máshol látszik (pl. ECAM oldalváltás a kijelzőn), akkor rendben lehet.")
    w("")

    problems = [r for r in rows if r["fix"]]
    w(f"## Teendők ({len(problems)} gomb)")
    w("")
    w("| # | Terület | Panel | Tooltip | Parancs | Probléma | Javítás | Sor |")
    w("|---|---|---|---|---|---|---|---|")
    order = {"Szöveg (obj): parancsnév": 0, "Ellenőrizni": 1, "Lua: handler": 2,
             "Szöveg (obj): Lua parancsra cserélni?": 3,
             "X-Plane-ben ellenőrizni (animáció/fény hiányozhat)": 4}
    for r in sorted(problems, key=lambda r: (min(order.get(f, 9) for f in r["fix"]), r["area"], r["panel"], r["n"])):
        w(f"| {r['n']} | {r['area'][2:]} | {r['panel']} | {md_escape(r['tooltip'])} | "
          f"{'<br>'.join('`'+t+'`' for t in r['targets'])} | {md_escape('; '.join(r['notes']))} | "
          f"{'; '.join(r['fix'])} | [{r['line']}](../MAD_A320/Cockpit.obj#L{r['line']}) |")
    w("")

    w("## Összes kattintható terület, terület és panel szerint")
    for area in sorted({r["area"] for r in rows}):
        area_rows = [r for r in rows if r["area"] == area]
        w("")
        w(f"### {area[2:]} ({len(area_rows)})")
        w("")
        w("| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |")
        w("|---|---|---|---|---|---|---|---|---|")
        for r in sorted(area_rows, key=lambda r: (r["panel"], r["pos"][2], r["pos"][0])):
            w(f"| {r['n']} | {r['panel']} | {md_escape(r['tooltip'])} | {r['kind']} | "
              f"{'<br>'.join('`'+t+'`' for t in r['targets'])} | {r['source']} | {r['feedback']} | "
              f"{'; '.join(r['fix']) or '–'} | [{r['line']}](../MAD_A320/Cockpit.obj#L{r['line']}) |")
    w("")

    w(f"## Lua parancsok gomb nélkül ({len(unbound)})")
    w("")
    w("Ezeket a Lua (az A330-ból örökölt) létrehozza, de a `Cockpit.obj` egyik kattintható területe sem hívja. "
      "Egy részük az A320-on nem létező kapcsoló.")
    by_panel = defaultdict(list)
    for u in unbound:
        by_panel[u["panel"]].append(u)
    for panel in sorted(by_panel):
        w("")
        w(f"### {panel} ({len(by_panel[panel])})")
        w("")
        w("| Parancs | Leírás | Modul | Állapot |")
        w("|---|---|---|---|")
        for u in sorted(by_panel[panel], key=lambda u: u["name"]):
            status = u["status"] + (f" ({', '.join(u['objs'])})" if u["objs"] else "")
            w(f"| `{u['name']}` | {md_escape(u['desc'])} | {u['module']} | {status} |")
    w("")
    OUT_MD.parent.mkdir(exist_ok=True)
    OUT_MD.write_text("\n".join(lines), encoding="utf-8")


def write_csv(rows):
    with OUT_CSV.open("w", newline="", encoding="utf-8") as f:
        wr = csv.writer(f)
        wr.writerow(["n", "obj_line", "area", "panel", "tooltip", "type", "targets", "source",
                     "feedback", "moves_with_datarefs", "notes", "fix", "x", "y", "z"])
        for r in rows:
            wr.writerow([r["n"], r["line"], r["area"][2:], r["panel"], r["tooltip"], r["kind"],
                         " | ".join(r["targets"]), r["source"], r["feedback"], " | ".join(r["moves_with"]),
                         "; ".join(r["notes"]), "; ".join(r["fix"]),
                         *(f"{c:.3f}" for c in r["pos"])])


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--commands-txt", type=Path, help="X-Plane Resources/plugins/Commands.txt")
    args = ap.parse_args()

    sim_known = None
    if args.commands_txt:
        sim_known = {l.split()[0] for l in args.commands_txt.read_text(errors="replace").splitlines() if l.strip()}

    manips = parse_cockpit_obj(COCKPIT_OBJ)
    lua_cmds, overrides, dynamic = parse_lua(SCRIPTS_DIR)
    obj_refs = datarefs_used_by_objs(ACF_DIR)
    rows = analyse(manips, lua_cmds, overrides, dynamic, obj_refs, sim_known)
    unbound = unbound_commands(lua_cmds, dynamic, manips, obj_refs)
    write_markdown(rows, unbound, sim_known is not None)
    write_csv(rows)
    print(f"{len(rows)} manipulators, {len(unbound)} unbound Lua commands -> "
          f"{OUT_MD.relative_to(ROOT)}, {OUT_CSV.relative_to(ROOT)}", file=sys.stderr)


if __name__ == "__main__":
    main()
