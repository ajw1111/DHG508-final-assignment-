#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Extract the game content out of the single-file web game (template.html) into
data a Godot project can read:  godot/data/nodes.json, godot/data/meta.json,
godot/data/map.json and the historical plates as images in
godot/assets/plates/.

The web game keeps its story as one large JavaScript literal.  Rather than
copy the text by hand (27 scenes, 60 choices, long bilingual prose) this
script parses that literal, and compiles the little `act` / `next` functions
into a small declarative operation list that the Godot side can interpret.

    python3 tools/extract_godot_data.py
"""

import base64
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
HTML = os.path.join(ROOT, "template.html")
# the portrait lives in the built version, which has the {{PORTRAIT}} slot filled
BUILT = os.path.join(ROOT, "index.html")
OUT_DIR = os.path.join(ROOT, "godot")
DATA_DIR = os.path.join(OUT_DIR, "data")
PLATE_DIR = os.path.join(OUT_DIR, "assets", "plates")


# --------------------------------------------------------------------------
# a small JavaScript literal parser (objects, arrays, strings, functions)
# --------------------------------------------------------------------------
class JSParser:
    IDENT = re.compile(r"[A-Za-z_$][\w$]*")
    NUMBER = re.compile(r"-?\d+(?:\.\d+)?")

    def __init__(self, text):
        self.t = text
        self.i = 0

    # -- whitespace and comments -------------------------------------------
    def ws(self):
        t, n = self.t, len(self.t)
        while self.i < n:
            c = t[self.i]
            if c in " \t\r\n":
                self.i += 1
            elif c == "/" and t.startswith("//", self.i):
                j = t.find("\n", self.i)
                self.i = n if j < 0 else j
            elif c == "/" and t.startswith("/*", self.i):
                j = t.find("*/", self.i)
                self.i = n if j < 0 else j + 2
            else:
                break

    # -- raw block, used to keep function bodies verbatim ------------------
    def raw_block(self, start):
        """start points at '{'.  Returns (body, index_after_closing_brace)."""
        t, n = self.t, len(self.t)
        assert t[start] == "{"
        depth = 0
        i = start
        while i < n:
            c = t[i]
            if c in "\"'":
                q = c
                i += 1
                while i < n:
                    if t[i] == "\\":
                        i += 2
                        continue
                    if t[i] == q:
                        break
                    i += 1
            elif c == "/" and t.startswith("//", i):
                j = t.find("\n", i)
                i = n if j < 0 else j
            elif c == "/" and t.startswith("/*", i):
                j = t.find("*/", i)
                i = n if j < 0 else j + 2
            elif c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    return t[start + 1:i], i + 1
            i += 1
        raise ValueError("unbalanced block")

    # -- values ------------------------------------------------------------
    def value(self):
        self.ws()
        if self.i >= len(self.t):
            return None
        c = self.t[self.i]
        if c == "{":
            return self.obj()
        if c == "[":
            return self.arr()
        if c in "\"'":
            return self.string()
        if c == "-" or c.isdigit():
            m = self.NUMBER.match(self.t, self.i)
            self.i = m.end()
            v = float(m.group(0))
            return int(v) if v == int(v) else v
        if self.t.startswith("function", self.i):
            return self.function()
        m = self.IDENT.match(self.t, self.i)
        if not m:
            raise ValueError("unexpected character %r at %d" % (c, self.i))
        w = m.group(0)
        self.i = m.end()
        if w == "true":
            return True
        if w == "false":
            return False
        if w in ("null", "undefined"):
            return None
        return {"__ident__": w}

    def string(self):
        q = self.t[self.i]
        self.i += 1
        out = []
        while self.i < len(self.t):
            c = self.t[self.i]
            if c == "\\":
                nxt = self.t[self.i + 1]
                if nxt == "u":
                    out.append(chr(int(self.t[self.i + 2:self.i + 6], 16)))
                    self.i += 6
                    continue
                if nxt == "x":
                    out.append(chr(int(self.t[self.i + 2:self.i + 4], 16)))
                    self.i += 4
                    continue
                out.append({"n": "\n", "t": "\t", "r": "\r", "b": "\b",
                            "f": "\f", "\\": "\\", '"': '"', "'": "'",
                            "/": "/"}.get(nxt, nxt))
                self.i += 2
                continue
            if c == q:
                self.i += 1
                break
            out.append(c)
            self.i += 1
        return "".join(out)

    def function(self):
        self.i += len("function")
        self.ws()
        if self.i < len(self.t) and self.t[self.i] == "(":
            depth = 0
            while self.i < len(self.t):
                if self.t[self.i] == "(":
                    depth += 1
                elif self.t[self.i] == ")":
                    depth -= 1
                    if depth == 0:
                        self.i += 1
                        break
                self.i += 1
        self.ws()
        body, self.i = self.raw_block(self.i)
        return {"__fn__": body}

    def obj(self):
        self.i += 1
        d = {}
        while True:
            self.ws()
            if self.i >= len(self.t):
                break
            if self.t[self.i] == "}":
                self.i += 1
                break
            if self.t[self.i] in "\"'":
                key = self.string()
            else:
                m = self.IDENT.match(self.t, self.i)
                key = m.group(0)
                self.i = m.end()
            self.ws()
            if self.i < len(self.t) and self.t[self.i] == ":":
                self.i += 1
            d[key] = self.value()
            self.ws()
            if self.i < len(self.t) and self.t[self.i] == ",":
                self.i += 1
        return d

    def arr(self):
        self.i += 1
        out = []
        while True:
            self.ws()
            if self.i >= len(self.t):
                break
            if self.t[self.i] == "]":
                self.i += 1
                break
            out.append(self.value())
            self.ws()
            if self.i < len(self.t) and self.t[self.i] == ",":
                self.i += 1
        return out


def grab_literal(src, name):
    """Return the parsed value of `var <name> = <literal>;` in src."""
    m = re.search(r"\bvar\s+%s\s*=\s*" % re.escape(name), src)
    if not m:
        raise KeyError(name)
    p = JSParser(src)
    p.i = m.end()
    return p.value()


# --------------------------------------------------------------------------
# compiling the little functions into declarative operations
# --------------------------------------------------------------------------
def split_statements(body):
    """Split a JS body into top-level statements (';' separated)."""
    out, buf = [], ""
    i, depth = 0, 0
    while i < len(body):
        c = body[i]
        if c in "\"'":
            q = c
            buf += c
            i += 1
            while i < len(body):
                buf += body[i]
                if body[i] == "\\":
                    buf += body[i + 1]
                    i += 2
                    continue
                if body[i] == q:
                    i += 1
                    break
                i += 1
            continue
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
        if c == ";" and depth == 0:
            if buf.strip():
                out.append(buf.strip())
            buf = ""
            i += 1
            continue
        buf += c
        i += 1
    if buf.strip():
        out.append(buf.strip())
    return out


def balanced_block(src, start):
    """start points at '{'; returns (inner, index after '}')."""
    p = JSParser(src)
    return p.raw_block(start)


def compile_condition(cond):
    """Compile a JS condition into a small dict the Godot side can read."""
    c = " ".join(cond.split()).strip()
    if c.startswith("return"):
        c = c[6:].strip().rstrip(";").strip()
    m = re.match(r"^chance\((\d+(?:\.\d+)?)\)$", c)
    if m:
        return {"op": "chance", "p": float(m.group(1))}
    m = re.match(r"^!\s*gift\(\"([^\"]+)\"\)\.spent$", c)
    if m:
        return {"op": "giftUnused", "id": m.group(1)}
    m = re.match(r"^gift\(\"([^\"]+)\"\)\.spent$", c)
    if m:
        return {"op": "giftSpent", "id": m.group(1)}
    m = re.match(r"^(?:st|state)\.([A-Za-z_$][\w$]*)\s*(>=|<=|===|==|!==|!=|>|<)\s*(.+)$", c)
    if m:
        field, op, val = m.group(1), m.group(2), m.group(3).strip().rstrip(";").strip()
        if val.startswith('"') and val.endswith('"'):
            val = val[1:-1]
        elif val in ("true", "false"):
            val = (val == "true")
        elif val == "DEADLINE":
            val = "DEADLINE"
        else:
            try:
                val = float(val)
                val = int(val) if val == int(val) else val
            except ValueError:
                pass
        return {"op": "cmp", "field": field, "cmp": op, "value": val}
    m = re.match(r"^(?:st|state)\.([A-Za-z_$][\w$]*)$", c)
    if m:
        return {"op": "cmp", "field": m.group(1), "cmp": "==", "value": True}
    return {"op": "raw", "expr": c}


def compile_ops(body):
    """Compile a JS function body into a list of declarative operations."""
    ops = []
    for stmt in split_statements(body):
        stmt = stmt.strip()
        if not stmt:
            continue
        # if / else-if / else
        if stmt.startswith("if(") or stmt.startswith("if ("):
            m = re.match(r"^if\s*\((.*?)\)\s*\{", stmt, re.S)
            if not m:
                continue
            cond = compile_condition(m.group(1))
            rest = stmt[m.end() - 1:]
            inner, after = balanced_block(rest, 0)
            branches = [{"cond": cond, "ops": compile_ops(inner)}]
            tail = rest[after:].strip()
            while tail.startswith("else"):
                tail = tail[4:].strip()
                if tail.startswith("if"):
                    m2 = re.match(r"^if\s*\((.*?)\)\s*\{", tail, re.S)
                    if not m2:
                        break
                    c2 = compile_condition(m2.group(1))
                    tail2 = tail[m2.end() - 1:]
                    inner2, after2 = balanced_block(tail2, 0)
                    branches.append({"cond": c2, "ops": compile_ops(inner2)})
                    tail = tail2[after2:].strip()
                elif tail.startswith("{"):
                    inner3, after3 = balanced_block(tail, 0)
                    branches.append({"cond": None, "ops": compile_ops(inner3)})
                    tail = tail[after3:].strip()
                else:
                    break
            ops.append({"op": "if", "branches": branches})
            continue
        # simple statements
        m = re.match(r"^log\((.*)\)$", stmt, re.S)
        if m:
            args = split_args(m.group(1))
            en = literal_string(args[0]) if args else ""
            zh = literal_string(args[1]) if len(args) > 1 else en
            ops.append({"op": "log", "en": en, "zh": zh})
            continue
        m = re.match(r"^addF\((\{.*\})\)$", stmt, re.S)
        if m:
            diff = parse_diff(m.group(1))
            if diff is not None:
                ops.append({"op": "addF", "d": diff})
            continue
        m = re.match(r"^findSecret\(\"([^\"]+)\"\)$", stmt)
        if m:
            ops.append({"op": "secret", "id": m.group(1)})
            continue
        m = re.match(r"^gift\(\"([^\"]+)\"\)\.([A-Za-z_$][\w$]*)\s*=\s*(true|false)$", stmt)
        if m:
            ops.append({"op": "gift", "id": m.group(1), "field": m.group(2),
                        "value": m.group(3) == "true"})
            continue
        m = re.match(r"^state\.gifts\[(\d+)\]\.([A-Za-z_$][\w$]*)\s*=\s*(true|false)$", stmt)
        if m:
            ops.append({"op": "giftIndex", "index": int(m.group(1)),
                        "field": m.group(2), "value": m.group(3) == "true"})
            continue
        m = re.match(r"^state\.([A-Za-z_$][\w$]*)\s*=\s*(.+)$", stmt, re.S)
        if m:
            field, val = m.group(1), m.group(2).strip()
            if field == "echo":
                ops.append({"op": "echo", "value": parse_echo(val)})
            else:
                ops.append({"op": "set", "field": field, "value": literal_value(val)})
            continue
        m = re.match(r"^state\.([A-Za-z_$][\w$]*)\s*([+\-])=\s*(.+)$", stmt, re.S)
        if m:
            ops.append({"op": "add", "field": m.group(1),
                        "value": literal_value(m.group(3).strip())})
            continue
        m = re.match(r"^pendingWords\s*=\s*(.+)$", stmt, re.S)
        if m:
            ops.append({"op": "pending", "value": literal_value(m.group(1).strip())})
            continue
        if re.match(r"^playCoin\(\)$", stmt):
            ops.append({"op": "coin"})
            continue
        if re.match(r"^playClick\(\)$", stmt):
            ops.append({"op": "click"})
            continue
        if re.match(r"^state\.echo=\{", stmt):
            continue
        # anything we do not understand is kept verbatim so nothing is lost
        ops.append({"op": "raw", "js": stmt})
    return ops


def split_args(text):
    args, buf, depth = [], "", 0
    i = 0
    while i < len(text):
        c = text[i]
        if c in "\"'":
            q = c
            buf += c
            i += 1
            while i < len(text):
                buf += text[i]
                if text[i] == "\\":
                    buf += text[i + 1]
                    i += 2
                    continue
                if text[i] == q:
                    i += 1
                    break
                i += 1
            continue
        if c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
        if c == "," and depth == 0:
            args.append(buf.strip())
            buf = ""
            i += 1
            continue
        buf += c
        i += 1
    if buf.strip():
        args.append(buf.strip())
    return args


def literal_string(text):
    t = text.strip()
    if len(t) >= 2 and t[0] in "\"'":
        return t[1:-1].replace('\\"', '"').replace("\\'", "'")
    return t


def literal_value(text):
    t = text.strip()
    if t == "true":
        return True
    if t == "false":
        return False
    if t in ("null", "undefined"):
        return None
    if len(t) >= 2 and t[0] in "\"'":
        return literal_string(t)
    try:
        v = float(t)
        return int(v) if v == int(v) else v
    except ValueError:
        return t


def parse_diff(text):
    """Parse {silver:50, face:6} into a dict, or None."""
    t = text.strip()
    if not (t.startswith("{") and t.endswith("}")):
        return None
    out = {}
    for part in split_args(t[1:-1]):
        if ":" not in part:
            continue
        k, v = part.split(":", 1)
        out[k.strip()] = literal_value(v.strip())
    return out


def parse_echo(text):
    t = text.strip()
    if not (t.startswith("{") and t.endswith("}")):
        return {"en": "", "zh": ""}
    out = {"en": "", "zh": ""}
    for part in split_args(t[1:-1]):
        if ":" not in part:
            continue
        k, v = part.split(":", 1)
        out[k.strip()] = literal_string(v.strip())
    return out


# --------------------------------------------------------------------------
# main extraction
# --------------------------------------------------------------------------
def clean_node(node):
    """Turn one NODES entry into a plain, Godot-friendly dictionary."""
    if not isinstance(node, dict):
        return None
    out = {}
    for key, value in node.items():
        if key == "act":
            out["act"] = compile_ops(value["__fn__"]) if isinstance(value, dict) and "__fn__" in value else []
        elif key == "onEnter":
            out["onEnter"] = compile_ops(value["__fn__"]) if isinstance(value, dict) and "__fn__" in value else []
        elif key == "next":
            if isinstance(value, dict) and "__fn__" in value:
                out["nextFn"] = compile_next(value["__fn__"])
            else:
                out["next"] = value
        elif key == "if":
            if isinstance(value, dict) and "__fn__" in value:
                out["if"] = compile_condition(value["__fn__"])
            else:
                out["if"] = value
        elif key == "simIf":
            sim = []
            for entry in value or []:
                cond = compile_condition(entry["if"]["__fn__"]) if isinstance(entry.get("if"), dict) and "__fn__" in entry["if"] else None
                turn = entry.get("turn", {})
                sim.append({"cond": cond, "turn": turn})
            out["simIf"] = sim
        elif key == "choices":
            out["choices"] = [clean_choice(c) for c in (value or [])]
        elif key == "companions":
            comps = []
            for c in value or []:
                item = {k: v for k, v in c.items() if k != "act"}
                if "act" in c and isinstance(c["act"], dict):
                    item["act"] = compile_ops(c["act"]["__fn__"])
                if "if" in c and isinstance(c["if"], dict) and "__fn__" in c["if"]:
                    item["if"] = compile_condition(c["if"]["__fn__"])
                comps.append(item)
            out["companions"] = comps
        elif key == "gamble":
            out["gamble"] = value
        else:
            out[key] = value
    return out


def compile_next(body):
    """next:function(){ ... } — a few shapes only."""
    code = " ".join(body.split())
    m = re.match(r"^return\s+([A-Za-z_$][\w$]*)\s*;?$", code)
    if m:
        return {"kind": "node", "id": m.group(1)}
    m = re.match(r"^return\s+state\.route===\"sea\"\?\"([A-Za-z_$][\w$]*)\":\(state\.route===\"canal\"\?\"([A-Za-z_$][\w$]*)\":\"([A-Za-z_$][\w$]*)\"\);?$", code)
    if m:
        return {"kind": "route", "sea": m.group(1), "canal": m.group(2), "mule": m.group(3)}
    m = re.match(r"^return\s+(.+);?$", code)
    if m:
        return {"kind": "expr", "expr": m.group(1)}
    return {"kind": "expr", "expr": code}


def clean_choice(c):
    out = {}
    for k, v in c.items():
        if k == "if" and isinstance(v, dict) and "__fn__" in v:
            out["if"] = compile_condition(v["__fn__"])
        elif k == "act" and isinstance(v, dict) and "__fn__" in v:
            out["act"] = compile_ops(v["__fn__"])
        elif k == "next" and isinstance(v, dict) and "__fn__" in v:
            out["nextFn"] = compile_next(v["__fn__"])
        else:
            out[k] = v
    return out


def extract_events(src):
    """The road events (EVENTS) are node factories; parse what they return."""
    m = re.search(r"\bvar\s+EVENTS\s*=\s*", src)
    if not m:
        return []
    p = JSParser(src)
    p.i = m.end()
    events = p.value()
    out = []
    for ev in events or []:
        maker = ev.get("make")
        if not isinstance(maker, dict) or "__fn__" not in maker:
            continue
        body = maker["__fn__"]
        # the factory returns an object literal (possibly from an if/else)
        found = None
        idx = 0
        while True:
            k = body.find("return", idx)
            if k < 0:
                break
            j = body.find("{", k)
            if j < 0:
                break
            try:
                q = JSParser(body)
                q.i = j
                found = q.value()
                break
            except Exception:
                idx = j + 1
        if not isinstance(found, dict):
            continue
        node = clean_node(found)
        cond = ev.get("cond")
        node["eventId"] = ev.get("id")
        if isinstance(cond, dict) and "__fn__" in cond:
            node["cond"] = compile_condition(cond["__fn__"])
        out.append(node)
    return out


def extract_plates(src, panel_key=None):
    """Pull every historical plate out of the page.

    Most panels hold one JPEG; the tent holds several (the tent painting, the
    Qianlong portrait, the banquet scroll); the road panels are inline SVG.
    """
    os.makedirs(PLATE_DIR, exist_ok=True)
    panel_ids = re.findall(r'id="(p[A-Z][A-Za-z]*)"', src)
    plates = {}
    for pid in panel_ids:
        start = src.find('id="%s"' % pid)
        if start < 0:
            continue
        window = src[start:]
        # cut the window at the next panel so we do not steal another plate
        nxt = re.search(r'id="p[A-Z][A-Za-z]*"', window[12:])
        if nxt:
            window = window[:12 + nxt.start()]
        images = re.findall(r'data:image/(\w+);base64,([^"]+)"', window)
        files = []
        for i, (fmt, b64) in enumerate(images, 1):
            ext = "jpg" if fmt.lower() in ("jpeg", "jpg") else fmt.lower()
            name = "%s%s.%s" % (pid.lower(), "" if len(images) == 1 else "_%d" % i, ext)
            with open(os.path.join(PLATE_DIR, name), "wb") as fh:
                fh.write(base64.b64decode(b64))
            files.append("res://assets/plates/" + name)
        if not files:
            m = re.search(r"<svg\b.*?</svg>", window, re.S)
            if m:
                name = pid.lower() + ".svg"
                with open(os.path.join(PLATE_DIR, name), "w", encoding="utf-8") as fh:
                    fh.write(m.group(0))
                files.append("res://assets/plates/" + name)
        if files:
            key = (panel_key or {}).get(pid, pid)
            plates[key] = files
    return plates


def grab_optional(src, name, default):
    """grab_literal, but a table the page does not have is simply absent."""
    try:
        return grab_literal(src, name)
    except Exception:
        return default


# --------------------------------------------------------------------------
# the route map: turn the SVG paths into polylines the Godot side can draw
# --------------------------------------------------------------------------
PATH_TOKEN = re.compile(r"[MmLlCcQqZzHhVv]|-?\d*\.?\d+(?:e-?\d+)?")


def parse_path(d, steps=14):
    """SVG path data -> a list of points (one polyline per subpath)."""
    tokens = PATH_TOKEN.findall(d)
    subs, cur = [], []
    x = y = 0.0
    start = (0.0, 0.0)
    cmd = None
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        if tok.isalpha():
            cmd = tok
            i += 1
            if cmd in "Zz":
                if cur:
                    subs.append(cur)
                    cur = []
                x, y = start
                continue
        if cmd is None:
            break
        rel = cmd.islower()
        c = cmd.upper()

        def num(k):
            return float(tokens[i + k])

        if c == "M":
            nx, ny = num(0), num(1)
            if rel:
                nx, ny = x + nx, y + ny
            if cur:
                subs.append(cur)
            cur = [(nx, ny)]
            start = (nx, ny)
            x, y = nx, ny
            i += 2
            cmd = "l" if rel else "L"
        elif c == "L":
            nx, ny = num(0), num(1)
            if rel:
                nx, ny = x + nx, y + ny
            cur.append((nx, ny))
            x, y = nx, ny
            i += 2
        elif c == "H":
            nx = num(0) + (x if rel else 0.0)
            cur.append((nx, y))
            x = nx
            i += 1
        elif c == "V":
            ny = num(0) + (y if rel else 0.0)
            cur.append((x, ny))
            y = ny
            i += 1
        elif c == "C":
            x1, y1, x2, y2, nx, ny = (num(0), num(1), num(2), num(3), num(4), num(5))
            if rel:
                x1, y1, x2, y2, nx, ny = x + x1, y + y1, x + x2, y + y2, x + nx, y + ny
            for s in range(1, steps + 1):
                t = s / steps
                u = 1 - t
                cur.append((u * u * u * x + 3 * u * u * t * x1 + 3 * u * t * t * x2 + t * t * t * nx,
                            u * u * u * y + 3 * u * u * t * y1 + 3 * u * t * t * y2 + t * t * t * ny))
            x, y = nx, ny
            i += 6
        elif c == "Q":
            x1, y1, nx, ny = num(0), num(1), num(2), num(3)
            if rel:
                x1, y1, nx, ny = x + x1, y + y1, x + nx, y + ny
            for s in range(1, steps + 1):
                t = s / steps
                u = 1 - t
                cur.append((u * u * x + 2 * u * t * x1 + t * t * nx,
                            u * u * y + 2 * u * t * y1 + t * t * ny))
            x, y = nx, ny
            i += 4
        else:
            i += 1
    if cur:
        subs.append(cur)
    return [[[round(px, 2), round(py, 2)] for px, py in sub] for sub in subs]


def layer_svg(src, layer_id):
    m = re.search(r'<div class="mapLayer" id="%s">\s*(<svg.*?</svg>)' % layer_id, src, re.S)
    return m.group(1) if m else ""


def paths_with_class(svg, cls, steps=14):
    out = []
    for m in re.finditer(r'<path[^>]*class="%s"[^>]*d="([^"]+)"' % cls, svg):
        out.extend(parse_path(m.group(1), steps))
    return out


def paths_with_id(svg, pid, steps=14):
    m = re.search(r'<path[^>]*id="%s"[^>]*d="([^"]+)"' % pid, svg)
    return parse_path(m.group(1), steps) if m else []


def extract_map(src):
    """The three-layer route map, flattened into polylines."""
    sea_layer = layer_svg(src, "lyrSea")
    land_layer = layer_svg(src, "lyrLand")
    top_layer = layer_svg(src, "lyrTop")
    islands = []
    for m in re.finditer(r'<ellipse class="isl" cx="([\d.]+)" cy="([\d.]+)" rx="([\d.]+)" ry="([\d.]+)"', land_layer):
        islands.append({k: float(v) for k, v in zip(("cx", "cy", "rx", "ry"), m.groups())})
    dots = []
    for m in re.finditer(r'<circle class="citydot"[^>]*?cx="([\d.]+)"[^>]*?cy="([\d.]+)"[^>]*?r="([\d.]+)"', top_layer):
        dots.append([float(m.group(1)), float(m.group(2)), float(m.group(3))])
    labels = []
    for m in re.finditer(r'<text class="lbl" x="([\d.]+)" y="([\d.]+)"([^>]*)>([^<]*)</text>', top_layer):
        attrs = m.group(3)
        size = re.search(r'font-size="([\d.]+)"', attrs)
        opacity = re.search(r'opacity="\.([\d.]+)"', attrs)
        labels.append({
            "x": float(m.group(1)), "y": float(m.group(2)), "text": m.group(4),
            "size": float(size.group(1)) if size else 10.5,
            "opacity": float("0." + opacity.group(1)) if opacity else 1.0,
        })
    return {
        "width": 760, "height": 620,
        "sea": paths_with_class(sea_layer, "sea", 18),
        "rivers": paths_with_class(sea_layer, "river"),
        "coast": paths_with_class(land_layer, "coast", 18),
        "islands": islands,
        "canals": paths_with_class(land_layer, "canal", 18),
        "walls": paths_with_class(land_layer, "wall", 18),
        "routes": {
            "sea": paths_with_id(top_layer, "routeSea", 18),
            "canal": paths_with_id(top_layer, "routeCanal", 18),
            "mule": paths_with_id(top_layer, "routeMule", 18),
        },
        "imperial": paths_with_class(top_layer, "imperial", 18),
        "dots": dots,
        "labels": labels,
    }


def extract_captions(src):
    """The caption under each plate, keyed by the panel's DOM id."""
    caps = {}
    for m in re.finditer(r'<div class="scenePanel" id="(p[A-Za-z]+)">(.*?)(?=<div class="scenePanel"|<div class="sceneTitle"|$)', src, re.S):
        cap = re.search(r'<div class="pcap">(.*?)</div>', m.group(2), re.S)
        if cap:
            text = re.sub(r"<[^>]+>", "", cap.group(1))
            caps[m.group(1)] = text.replace("&amp;", "&").strip()
    return caps


def extract_portrait():
    """The 職貢圖 portrait: template.html has a {{PORTRAIT}} slot, the built
    page has the image itself."""
    if not os.path.exists(BUILT):
        return ""
    src = open(BUILT, encoding="utf-8").read()
    m = re.search(r'<img id="portrait" src="data:image/(\w+);base64,([^"]+)"', src)
    if not m:
        return ""
    ext = "jpg" if m.group(1).lower() in ("jpeg", "jpg") else m.group(1).lower()
    name = "portrait." + ext
    with open(os.path.join(PLATE_DIR, name), "wb") as fh:
        fh.write(base64.b64decode(m.group(2)))
    return "res://assets/plates/" + name


def main():
    src = open(HTML, encoding="utf-8").read()

    nodes_raw = grab_literal(src, "NODES")
    refs = grab_literal(src, "REFS")
    reflinks = grab_optional(src, "REFLINKS", {"en": [], "zh": []})
    simvoice = grab_literal(src, "SIMVOICE")
    react = grab_literal(src, "REACT")
    speak_cues = grab_literal(src, "SPEAK")
    panel_key = grab_literal(src, "PANELKEY")

    nodes = {}
    for key, value in nodes_raw.items():
        cleaned = clean_node(value)
        if cleaned:
            nodes[key] = cleaned

    # the plates are re-written every run: no stale picture may linger
    if os.path.isdir(PLATE_DIR):
        for old in os.listdir(PLATE_DIR):
            if old.endswith(".jpg") or old.endswith(".png") or old.endswith(".svg"):
                os.remove(os.path.join(PLATE_DIR, old))
    plates = extract_plates(src, panel_key)
    portrait = extract_portrait()
    captions = {panel_key.get(k, k): v for k, v in extract_captions(src).items()}
    route_map = extract_map(src)

    gifts = [
        {"id": "vase", "n": "Blue Glass Vase 藍玻璃瓶", "nZh": "藍玻璃瓶"},
        {"id": "telescope", "n": "Astronomical Telescope 天文望遠鏡", "nZh": "天文望遠鏡"},
        {"id": "clock", "n": "London Bracket Clock 倫敦座鐘", "nZh": "倫敦座鐘"},
        {"id": "snuffbox", "n": "Silver Snuffbox 銀鼻煙盒", "nZh": "銀鼻煙盒"},
        {"id": "porcelain", "n": "Wedgwood Porcelain 威基伍德瓷", "nZh": "威基伍德瓷器"},
        {"id": "airpump", "n": "Model Air-Pump 抽氣機模型", "nZh": "抽氣機模型"},
    ]

    # the SPEAK table carries the voice of the opening lines; fold it into the
    # voice profiles so one table answers "who speaks this and how"
    voices = dict(simvoice)
    for role, cue in (speak_cues or {}).items():
        if role in voices:
            voices[role].setdefault("mv", cue.get("mv", ""))
            voices[role].setdefault("mp", cue.get("mp", 40))
        else:
            voices[role] = {
                "mv": cue.get("mv", "Daniel"), "mp": cue.get("mp", 40),
                "prefs": cue.get("prefs", ["en-GB", "en"]),
                "lines": cue.get("lines", []),
            }

    meta = {
        "title": "The Blue Vase · 藍瓶貢使",
        "deadline": 52,
        "gifts": gifts,
        "panels": panel_key,
        "plates": plates,
        "captions": captions,
        "portrait": portrait,
        "voices": voices,
        "react": react,
        "reflinks": reflinks,
        "refs": refs,
        "cues": speak_cues,
        "start": "intro",
    }

    os.makedirs(DATA_DIR, exist_ok=True)
    with open(os.path.join(DATA_DIR, "nodes.json"), "w", encoding="utf-8") as fh:
        json.dump(nodes, fh, ensure_ascii=False, indent=1)
    with open(os.path.join(DATA_DIR, "meta.json"), "w", encoding="utf-8") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=1)
    with open(os.path.join(DATA_DIR, "map.json"), "w", encoding="utf-8") as fh:
        json.dump(route_map, fh, ensure_ascii=False, indent=1)

    # a quick report
    nchoices = sum(len(n.get("choices") or []) for n in nodes.values())
    nops = 0
    uncompiled = 0
    raws = []
    for n in nodes.values():
        stack = [n]
        while stack:
            item = stack.pop()
            if isinstance(item, dict):
                for op in item.get("act") or []:
                    nops += 1
                    if op.get("op") == "raw":
                        uncompiled += 1
                        raws.append(op["js"])
                for op in item.get("onEnter") or []:
                    nops += 1
                    if op.get("op") == "raw":
                        uncompiled += 1
                        raws.append(op["js"])
                for c in item.get("choices") or []:
                    stack.append(c)
    print("scenes            : %d" % len(nodes))
    print("choices           : %d" % nchoices)
    print("compiled actions  : %d ops (%d unrecognised)" % (nops, uncompiled))
    print("map polylines     : sea %d · land %d · top %d" % (
        len(route_map["sea"]), len(route_map["coast"]), len(route_map["routes"]["sea"])))
    print("plates written    : %d" % len(plates))
    for pid, res in sorted(plates.items()):
        print("   %-10s %s" % (pid, ", ".join(res)))
    if uncompiled:
        print("\nunrecognised statements:")
        for js in sorted(set(raws)):
            print("   ", js[:120])


if __name__ == "__main__":
    main()
