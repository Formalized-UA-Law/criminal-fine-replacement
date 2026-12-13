#!/usr/bin/env python3
"""Tie the fine-replacement kernel to lines of the Criminal Code.

Part 5 of article 53 replaces an unpaid fine by community works, correctional
works or imprisonment at written rates and within written limits. Part 3 of
article 57 replaces correctional works by a fine. This builder reads those
rules, the limits of articles 53, 56 and 57, the classes of article 12, and
every sanction of the Special Part that opens with a fine.

Only these wordings are read. A rule line that does not match its pattern, or
a sanction that opens with a fine and cannot be read, stops the build.
"""

from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CORPUS = ROOT.parent / "source-of-truth"
DEFAULT_SKELETON = ROOT.parent / "skeleton"

CORPUS_COMMIT = "736055ecb1cecf8a1a739a04ae59545ebcbd44fd"
SKELETON_COMMIT = "19efb0127dc0829e390e164e9a661e62ed630a57"
SOURCE_SHA256 = "eb134ee0ddcfbbf2c7dc6dbfc50c2d7ab06377df36506bbe954c23a2fa3d8d61"
NREG = "2341-14"
EDITION_DATE = "2026-11-28"
EXPECTED_ARTICLES = 566
SPECIAL_PART_FROM = 109

HEADING_RE = re.compile(r"^###### Стаття\s+(\d+(?:\s*-\s*\d+)*)\.?\s*(.*)$")
SECTION_RE = re.compile(r"^#{1,5}\s+\S")
LINK_RE = re.compile(r"\[([^\]]*)\]\([^)]*\)")

WORDS = {
    "одна": 1, "один": 1, "одного": 1, "однієї": 1, "два": 2, "двох": 2, "три": 3, "трьох": 3, "чотирьох": 4,
    "п'ять": 5, "п'яти": 5, "шести": 6, "семи": 7, "вісім": 8, "восьми": 8, "дев'яти": 9,
    "десять": 10, "десяти": 10, "одинадцяти": 11, "дванадцяти": 12, "тринадцяти": 13, "чотирнадцяти": 14, "п'ятнадцять": 15, "п'ятнадцяти": 15,
    "сімнадцяти": 17, "вісімнадцяти": 18,
    "двадцять": 20, "двадцяти": 20, "тридцяти": 30, "сорока": 40, "п'ятдесяти": 50, "шістдесяти": 60,
    "сімдесяти": 70, "вісімдесяти": 80, "дев'яноста": 90,
    "ста": 100, "двохсот": 200, "трьохсот": 300, "чотирьохсот": 400, "п'ятисот": 500,
    "шестисот": 600, "семисот": 700, "восьмисот": 800, "дев'ятисот": 900,
}
THOUSAND = {"тисячі", "тисяч"}
WORD = "(?:" + "|".join(sorted(list(WORDS) + list(THOUSAND) + ["півтори"], key=len, reverse=True)) + ")"
NUM = "(" + WORD + "(?: " + WORD + ")*)"
NMDG = " неоподатковуваних мінімумів доходів громадян"


class ParseError(ValueError):
    pass


def number(phrase: str) -> int:
    """`двадцяти п'яти тисяч` is 25000; `півтори тисячі` is 1500; `тисячі` is 1000."""
    tokens = phrase.split()
    if tokens == ["півтори", "тисячі"]:
        return 1500
    total = 0
    current = 0
    for token in tokens:
        if token in WORDS:
            value = WORDS[token]
            if current and not (current >= 100 > value or (20 <= current % 100 and current % 10 == 0 and value < 10)):
                raise ParseError(f"number: {phrase}")
            current += value
        elif token in THOUSAND:
            if total:
                raise ParseError(f"number: {phrase}")
            total = (current or 1) * 1000
            current = 0
        else:
            raise ParseError(f"number: {phrase}")
    if total + current == 0:
        raise ParseError(f"number: {phrase}")
    return total + current


def parse_key(raw: str) -> tuple[int, ...]:
    parts = tuple(int(piece) for piece in re.split(r"\s*-\s*", raw) if piece)
    if not parts or len(parts) > 3 or any(part <= 0 for part in parts):
        raise ParseError(f"article key: {raw}")
    return parts


def code_of(key: tuple[int, ...]) -> int:
    a = key[0]
    b = key[1] if len(key) > 1 else 0
    c = key[2] if len(key) > 2 else 0
    if b >= 100 or c >= 100:
        raise ParseError(f"article key does not fit the code: {key}")
    return a * 10000 + b * 100 + c


def soften(line: str) -> str:
    text = (
        line.replace("’", "'")
        .replace("‘", "'")
        .replace("ʼ", "'")
        .replace("`", "'")
    )
    text = LINK_RE.sub(r"\1", text)
    text = re.sub(r"<[^>]+>", " ", text)
    text = text.replace("\\", "")
    text = text.lower()
    text = re.sub(r"[^0-9a-zа-яіїєґ'\s]", " ", text)
    return re.sub(r"\s+", " ", text).strip()


# (name, article, line, pattern). Each group is a number written on the line.
RULES = [
    ("misdemeanor", "12", 558, "штрафу в розмірі не більше " + NUM + NMDG + " або інше покарання не пов'язане з позбавленням волі"),
    ("minor", "12", 564, "нетяжким злочином є .* штрафу в розмірі не більше " + NUM + NMDG + " або позбавлення волі на строк не більше " + NUM + " років$"),
    ("grave", "12", 567, "^5 тяжким злочином є .* штрафу в розмірі не більше " + NUM + NMDG + " або позбавлення волі на строк не більше " + NUM + " років$"),
    ("fineLimits", "53", 1275, "^2 розмір штрафу визначається судом з урахуванням майнового стану винного в межах від " + NUM + NMDG + " до " + NUM + NMDG + " якщо статтями цього кодексу не передбачено вищого розміру штрафу"),
    ("small", "53", 1296, "^5 у разі несплати штрафу в розмірі не більше " + NUM + NMDG + " та відсутності підстав для розстрочки його виплати суд замінює несплачену суму штрафу покаранням у виді громадських робіт із розрахунку " + NUM + " година громадських робіт за " + NUM + " установлений законодавством неоподатковуваний мінімум доходів громадян або виправними роботами із розрахунку " + NUM + " місяць виправних робіт за " + NUM + " установлених законодавством" + NMDG + " але на строк не більше " + NUM + " років$"),
    ("large", "53", 1299, "^у разі несплати штрафу в розмірі понад " + NUM + NMDG + " призначеного як основне покарання та відсутності підстав для розстрочки його виплати суд замінює несплачену суму штрафу покаранням у виді позбавлення волі із розрахунку " + NUM + " день позбавлення волі за " + NUM + NMDG + " у таких межах$"),
    ("bandMinor", "53", 1302, "^1 від " + NUM + " до " + NUM + " років позбавлення волі у випадку призначення штрафу за вчинення нетяжкого злочину$"),
    ("bandGrave", "53", 1305, "^2 від " + NUM + " до " + NUM + " років позбавлення волі у випадку призначення штрафу за вчинення тяжкого злочину$"),
    ("bandEspeciallyGrave", "53", 1308, "^3 від " + NUM + " до " + NUM + " років позбавлення волі у випадку призначення штрафу за вчинення особливо тяжкого злочину$"),
    ("community", "56", 1365, "^2 громадські роботи встановлюються на строк від " + NUM + " до " + NUM + " годин і відбуваються"),
    ("correctional", "57", 1377, "^1 покарання у виді виправних робіт встановлюється на строк від " + NUM + " місяців до " + NUM + " років і відбувається"),
    ("back", "57", 1383, "виправні роботи суд може замінити штрафом із розрахунку " + NUM + " встановлених законодавством" + NMDG + " за " + NUM + " місяць виправних робіт$"),
]
OVERFLOW = ("53", 1311, "^якщо під час розрахунку строку позбавлення волі цей строк становить більше встановлених цією частиною статті меж суд замінює покарання у виді штрафу покаранням у виді позбавлення волі на максимальний строк передбачений для злочину відповідної тяжкості цією частиною статті$")

EXPECTED_RULES = {
    "misdemeanor": [3000],
    "minor": [10000, 5],
    "grave": [25000, 10],
    "fineLimits": [30, 50000],
    "small": [3000, 1, 1, 1, 20, 2],
    "large": [3000, 1, 8],
    "bandMinor": [1, 5],
    "bandGrave": [5, 10],
    "bandEspeciallyGrave": [10, 12],
    "community": [60, 240],
    "correctional": [6, 2],
    "back": [3, 1],
    "overflow": [],
}

OPENING_RE = re.compile(r"^кара(?:є|ю)ться штрафом ")
FINE_RE = re.compile(
    r"^кара(?:є|ю)ться штрафом (?:(?:у|в) розмірі )?(?:від " + NUM + " до " + NUM + "|до " + NUM + "|" + NUM + ")" + NMDG
)
TERM = "(?:від " + NUM + " до " + NUM + "|до " + NUM + "|" + NUM + ") (?:років|року|рік)"
YEARS_RE = re.compile("на строк " + TERM)
IMPRISONMENT_RE = re.compile("(?<!довічним )позбавленням волі")
OWN_TERM_RE = re.compile("позбавленням волі (?:на строк |строком на )?" + TERM)
SAME_TERM = "позбавленням волі на той самий строк"


def term_of(match: re.Match) -> int:
    return number(match.group(2) or match.group(3) or match.group(4))


def sanction_in(soft: str) -> dict | None:
    """A sanction that opens with a fine: the fine and the highest term of imprisonment."""
    if not OPENING_RE.match(soft):
        return None
    fine = FINE_RE.match(soft)
    if not fine:
        raise ParseError("a fine that opens a sanction was left unread")
    if fine.group(1):
        low, high = number(fine.group(1)), number(fine.group(2))
        if not low < high:
            raise ParseError("fine range")
    elif fine.group(3):
        low, high = None, number(fine.group(3))
    else:
        low = high = number(fine.group(4))
    mentions = len(IMPRISONMENT_RE.findall(soft))
    term = None
    same = False
    if mentions > 1:
        raise ParseError("imprisonment named twice")
    if mentions == 1:
        own = OWN_TERM_RE.search(soft)
        at = soft.find(SAME_TERM)
        if own:
            term = term_of(own)
        elif at >= 0:
            before = list(YEARS_RE.finditer(soft[:at]))
            if not before or "на строк" in soft[before[-1].end() : at]:
                raise ParseError("«на той самий строк» without a term in years before it")
            term = term_of(before[-1])
            same = True
        else:
            raise ParseError("imprisonment without a term in years")
    return {"fineLow": low, "fineHigh": high, "term": term, "sameTerm": same}


def walk(lines: list[str]) -> dict:
    rules: dict[str, dict] = {}
    by_line = {line: (name, article, pattern) for name, article, line, pattern in RULES}
    by_line[OVERFLOW[1]] = ("overflow", OVERFLOW[0], OVERFLOW[2])
    sanctions: list[dict] = []
    article: dict | None = None
    seen: dict[tuple[int, ...], int] = defaultdict(int)
    headings = 0
    struck = False
    for line_no, line in enumerate(lines, 1):
        opening = "/\\*" in line
        closing = "\\*/" in line
        if line.lstrip().startswith(">"):
            if closing:
                struck = False
            continue
        heading = HEADING_RE.match(line)
        if heading:
            key = parse_key(heading.group(1))
            headings += 1
            seen[key] += 1
            article = {
                "key": key,
                "label": "-".join(str(piece) for piece in key),
                "code": code_of(key),
                "headingOrdinal": seen[key],
                "excluded": "виключено" in heading.group(2).lower(),
            }
            struck = (struck or opening) and not closing
            continue
        if SECTION_RE.match(line):
            article = None
            struck = (struck or opening) and not closing
            continue
        inside = struck or opening
        struck = (struck or opening) and not closing
        if inside or article is None or not line.strip() or line.startswith("<a "):
            continue
        soft = soften(line)
        base = {
            "article": article["label"],
            "code": article["code"],
            "headingOrdinal": article["headingOrdinal"],
            "line": line_no,
            "excluded": article["excluded"],
        }
        if line_no in by_line:
            name, expected_article, pattern = by_line[line_no]
            match = re.search(pattern, soft)
            if not match or article["label"] != expected_article:
                raise ParseError(f"line {line_no}: rule {name} does not match")
            values = [int(g) if g.isdigit() else number(g) for g in match.groups()]
            rules[name] = {**base, "values": values}
        if article["key"][0] >= SPECIAL_PART_FROM:
            try:
                found = sanction_in(soft)
            except (ParseError, KeyError) as exc:
                raise ParseError(f"line {line_no}: {exc}") from exc
            if found:
                sanctions.append({**base, **found})
    return {"rules": rules, "sanctions": sanctions, "headings": headings}


def git_head(path: Path) -> str:
    result = subprocess.run(
        ["git", "-C", str(path), "rev-parse", "HEAD"], check=True, capture_output=True, text=True
    )
    return result.stdout.strip()


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check_against_skeleton(records: list[dict], skeleton: Path) -> None:
    saved = json.loads((skeleton / "data" / "skeleton.json").read_text(encoding="utf-8"))
    act = next(item for item in saved["acts"] if item["slug"] == NREG)
    if act["lean"] != "criminal" or len(act["articles"]) != EXPECTED_ARTICLES:
        raise ParseError("skeleton criminal code changed")
    groups: dict[int, list[dict]] = defaultdict(list)
    for article in act["articles"]:
        groups[article["code"]].append(article)
    for record in records:
        group = groups.get(record["code"])
        if not group or len(group) != 1 or record["headingOrdinal"] != 1:
            raise ParseError(f"line {record['line']}: code {record['code']} is not one article")
        if group[0]["excluded"] or record["excluded"]:
            raise ParseError(f"line {record['line']}: excluded article")


def classes(rules: dict) -> dict:
    """The numbers of article 12 this slice needs."""
    return {
        "fineMisdemeanor": rules["misdemeanor"]["values"][0],
        "fineMinor": rules["minor"]["values"][0],
        "fineGrave": rules["grave"]["values"][0],
        "termMinor": rules["minor"]["values"][1],
        "termGrave": rules["grave"]["values"][1],
    }


def gravity_of(c: dict, s: dict) -> str:
    """Article 12, with part 7: where imprisonment is set, the term decides."""
    if s["term"] is not None:
        return by_term(c, s["term"])
    return by_fine(c, s["fineHigh"])


def by_term(c: dict, years: int) -> str:
    if years <= c["termMinor"]:
        return "minor"
    return "grave" if years <= c["termGrave"] else "especiallyGrave"


def by_fine(c: dict, fine: int) -> str:
    if fine <= c["fineMisdemeanor"]:
        return "misdemeanor"
    if fine <= c["fineMinor"]:
        return "minor"
    return "grave" if fine <= c["fineGrave"] else "especiallyGrave"



ORDER = ["minor", "grave", "especiallyGrave"]
BAND = {"minor": "bandMinor", "grave": "bandGrave", "especiallyGrave": "bandEspeciallyGrave"}
# Days in a year: a calendar fact, not a number of the Code. Used only as bounds.
SHORT_YEAR = 365
LONG_YEAR = 366


def tallies(data: dict) -> dict:
    """Counts stored next to the lists; Lean proves the same counts by `decide`."""
    rules = data["rules"]
    c = classes(rules)
    large = rules["large"]["values"][0]
    per_day = rules["large"]["values"][2]
    rows = [(s, gravity_of(c, s)) for s in data["sanctions"]]
    rows = [(s, g) for s, g in rows if g != "misdemeanor" and s["fineHigh"] > large]

    def below(s: dict, g: str) -> bool:
        return s["fineHigh"] < per_day * (rules[BAND[g]]["values"][0] * SHORT_YEAR)

    def above(s: dict, g: str) -> bool:
        low = s["fineLow"]
        return low is not None and per_day * (rules[BAND[g]]["values"][1] * LONG_YEAR) < low

    return {
        "largeFinePossible": {g: sum(x == g for _, x in rows) for g in ORDER},
        "wholeFineBelowBand": {g: sum(x == g and below(s, x) for s, x in rows) for g in ORDER},
        "lowestFineAboveBand": {g: sum(x == g and above(s, x) for s, x in rows) for g in ORDER},
    }


EXPECTED_SANCTIONS = 307
EXPECTED_TALLIES = {
    "largeFinePossible": {"minor": 128, "grave": 15, "especiallyGrave": 10},
    "wholeFineBelowBand": {"minor": 0, "grave": 4, "especiallyGrave": 0},
    "lowestFineAboveBand": {"minor": 0, "grave": 1, "especiallyGrave": 7},
}


def check_corpus(data: dict) -> None:
    values = {name: rule["values"] for name, rule in data["rules"].items()}
    if values != EXPECTED_RULES:
        raise ParseError(f"rules {values}")
    if len(data["sanctions"]) != EXPECTED_SANCTIONS:
        raise ParseError(f"sanction count {len(data['sanctions'])}")
    if data["tallies"] != EXPECTED_TALLIES:
        raise ParseError(f"tallies {data['tallies']}")


def self_test() -> None:
    for phrase, value in (
        ("двадцяти п'яти тисяч", 25000),
        ("півтори тисячі", 1500),
        ("тисячі", 1000),
        ("однієї тисячі", 1000),
        ("ста двадцяти тисяч", 120000),
        ("п'ятисот", 500),
    ):
        if number(phrase) != value:
            raise ParseError(f"number {phrase}")
    for bad in ("тисяч тисяч", "п'яти десяти", "ста ста"):
        try:
            number(bad)
        except ParseError:
            continue
        raise ParseError(f"accepted {bad!r}")
    one = sanction_in(
        soften(
            "карається штрафом від п’ятисот до тисячі неоподатковуваних мінімумів доходів громадян або арештом на строк "
            "до шести місяців, або обмеженням волі на строк до трьох років, або позбавленням волі на той самий строк."
        )
    )
    if one != {"fineLow": 500, "fineHigh": 1000, "term": 3, "sameTerm": True}:
        raise ParseError(f"same term {one}")
    two = sanction_in(soften("караються штрафом до п’яти тисяч неоподатковуваних мінімумів доходів громадян."))
    if two != {"fineLow": None, "fineHigh": 5000, "term": None, "sameTerm": False}:
        raise ParseError(f"open fine {two}")
    try:
        sanction_in(
            soften(
                "карається штрафом до ста неоподатковуваних мінімумів доходів громадян або арештом на строк до шести "
                "місяців, або позбавленням волі на той самий строк."
            )
        )
    except ParseError:
        pass
    else:
        raise ParseError("accepted a same term in months")



def lean_option(value: int | None) -> str:
    return "none" if value is None else f"some {value}"


def emit_lean(data: dict) -> str:
    r = {name: rule["values"] for name, rule in data["rules"].items()}
    ln = {name: rule["line"] for name, rule in data["rules"].items()}
    c = classes(data["rules"])
    t = data["tallies"]
    small, hours, per_hour, months, per_month, cap_years = r["small"]
    large, days, per_day = r["large"]
    if small != large or small != c["fineMisdemeanor"]:
        raise ParseError("article 53 part 5 splits fines at another number than article 12 part 2")
    if hours != 1 or months != 1 or days != 1 or r["back"][1] != 1:
        raise ParseError("a rate is not written per one hour, one month or one day")
    if r["bandMinor"][1] != r["bandGrave"][0] or r["bandGrave"][1] != r["bandEspeciallyGrave"][0]:
        raise ParseError("the bands of article 53 part 5 do not meet")
    bm, bg, be = r["bandMinor"], r["bandGrave"], r["bandEspeciallyGrave"]
    grave_gap = per_day * (bg[0] * SHORT_YEAR)
    esp_gap = per_day * (be[0] * SHORT_YEAR)
    esp_cap = per_day * (be[1] * LONG_YEAR)
    remainder = per_day * (bm[0] * SHORT_YEAR)
    if not (c["fineMinor"] < grave_gap and c["fineGrave"] < esp_gap):
        raise ParseError("the gaps below the bands are empty; the theorems below assume they are not")
    lp, wb, la = t["largeFinePossible"], t["wholeFineBelowBand"], t["lowestFineAboveBand"]
    lines = [
        "import CriminalFineReplacement.Basic",
        "",
        "set_option maxHeartbeats 0",
        "set_option maxRecDepth 100000",
        "",
        "namespace CriminalFineReplacement.Generated",
        "",
        "open CriminalFineReplacement",
        "",
        f"/- Corpus commit `{data['corpusCommit']}`. -/",
        "",
        f"/-- Article 12, lines {ln['misdemeanor']}, {ln['minor']}, {ln['grave']}. -/",
        "def classes : Classes :=",
        f"  {{ fineMisdemeanor := {c['fineMisdemeanor']}, fineMinor := {c['fineMinor']}, fineGrave := {c['fineGrave']},",
        f"    termMinor := {c['termMinor']}, termGrave := {c['termGrave']} }}",
        "",
        f"/-- Article 53 part 2, line {ln['fineLimits']}: the general limits of a fine, in minimums. -/",
        f"def fineLow : Nat := {r['fineLimits'][0]}",
        f"def fineHigh : Nat := {r['fineLimits'][1]}",
        "",
        f"/-- Article 53 part 5, lines {ln['small']} and {ln['large']}: the fine that splits the two branches. -/",
        f"def smallFine : Nat := {small}",
        "",
        f"/-- Line {ln['small']}: minimums for one hour of community works. -/",
        f"def perHour : Nat := {per_hour}",
        "",
        f"/-- Line {ln['small']}: minimums for one month of correctional works. -/",
        f"def perMonth : Nat := {per_month}",
        "",
        f"/-- Line {ln['small']}: correctional works by replacement last at most so many years. -/",
        f"def capYears : Nat := {cap_years}",
        "",
        f"/-- Line {ln['large']}: minimums for one day of imprisonment. -/",
        f"def perDay : Nat := {per_day}",
        "",
        f"/-- Lines {ln['bandMinor']}, {ln['bandGrave']}, {ln['bandEspeciallyGrave']}: the limits of imprisonment by replacement, in years. -/",
        "def band : Crime → Band",
        f"  | .minor => {{ low := {bm[0]}, high := {bm[1]} }}",
        f"  | .grave => {{ low := {bg[0]}, high := {bg[1]} }}",
        f"  | .especiallyGrave => {{ low := {be[0]}, high := {be[1]} }}",
        "",
        f"/-- Article 56 part 2, line {ln['community']}: community works, in hours. -/",
        f"def communityLow : Nat := {r['community'][0]}",
        f"def communityHigh : Nat := {r['community'][1]}",
        "",
        f"/-- Article 57 part 1, line {ln['correctional']}: correctional works start at so many months. -/",
        f"def correctionalLowMonths : Nat := {r['correctional'][0]}",
        "",
        f"/-- Article 57 part 3, line {ln['back']}: minimums of fine for one month of correctional works. -/",
        f"def backPerMonth : Nat := {r['back'][0]}",
        "",
        "/-- Every sanction of the Special Part that opens with a fine. `term = 0`: the",
        "sanction sets no imprisonment. -/",
        "def sanctions : List Sanction := [",
        *[
            f"  {{ line := {s['line']}, fineLow := {lean_option(s['fineLow'])}, fineHigh := {s['fineHigh']}, "
            f"term := {s['term'] or 0} }},"
            for s in data["sanctions"]
        ],
        "]",
        "",
        f"theorem sanction_count : sanctions.length = {len(data['sanctions'])} := rfl",
        "",
        "/-- Community works. An unpaid sum `u` of a fine up to `smallFine` gives `u / perHour`",
        "hours. For every sum above the limit of article 56 the hours pass that limit, and the",
        "branch reaches sums more than twelve times the limit. The text names no cap. -/",
        "theorem community_hours_pass_the_limit (u : Nat) (h : perHour * communityHigh < u) :",
        "    communityHigh < u ∧ 12 * (perHour * communityHigh) < smallFine := by",
        f"  have h1 : {per_hour} * {r['community'][1]} < u := h",
        f"  refine ⟨?_, by decide⟩",
        f"  show {r['community'][1]} < u",
        "  omega",
        "",
        "/-- The lowest fine of article 53 gives fewer hours than the lowest community works. -/",
        "theorem lowest_fine_is_under_the_community_floor : fineLow < perHour * communityLow := by decide",
        "",
        "/-- Correctional works. With twelve months in a year, the cap of two years is reached",
        "exactly above this sum; every larger unpaid sum gives the same two years. -/",
        "theorem correctional_cap_binds (u yearMonths : Nat) (hy : yearMonths = 12) :",
        f"    perMonth * (capYears * yearMonths) < u ↔ {per_month * cap_years * 12} < u := by",
        "  subst hy",
        f"  show {per_month} * ({cap_years} * 12) < u ↔ {per_month * cap_years * 12} < u",
        "  omega",
        "",
        "/-- That sum is well inside the branch, and the lowest fine is under the floor of",
        "correctional works. -/",
        "theorem correctional_cap_and_floor :",
        f"    {per_month * cap_years * 12} < smallFine ∧ fineLow < perMonth * correctionalLowMonths := by decide",
        "",
        "/-- Article 57 part 3 against article 53 part 5: a month of correctional works costs",
        "less minimums on the way back than it replaced. -/",
        "theorem month_is_priced_differently : backPerMonth < perMonth := by decide",
        "",
        "/-- Imprisonment, minor crime. Any fine above `smallFine`, wholly unpaid, reaches the",
        "lower end of one year, whatever the length of the year. -/",
        "theorem whole_fine_reaches_a_year (f yearDays : Nat) (hy : yearDays ≤ longYear)",
        "    (hf : smallFine < f) : ¬ belowBand perDay (band .minor) yearDays f := by",
        f"  have h1 : yearDays ≤ {LONG_YEAR} := hy",
        f"  have h2 : {small} < f := hf",
        f"  show ¬ f < {per_day} * ({bm[0]} * yearDays)",
        "  omega",
        "",
        "/-- Grave crime by its fine. Every fine in this gap, even wholly unpaid, gives fewer",
        "days than the lower end of the band. The gap is not empty. -/",
        "theorem grave_fine_can_miss_the_band (f yearDays : Nat) (hy : shortYear ≤ yearDays)",
        f"    (hf : f < {grave_gap}) : belowBand perDay (band .grave) yearDays f := by",
        f"  have h1 : {SHORT_YEAR} ≤ yearDays := hy",
        f"  show f < {per_day} * ({bg[0]} * yearDays)",
        "  omega",
        "",
        f"theorem grave_gap_is_not_empty : classes.fineMinor + 1 < {grave_gap} := by decide",
        "",
        "/-- Especially grave crime by its fine: the same below the band of ten years. -/",
        "theorem especially_grave_fine_can_miss_the_band (f yearDays : Nat) (hy : shortYear ≤ yearDays)",
        f"    (hf : f < {esp_gap}) : belowBand perDay (band .especiallyGrave) yearDays f := by",
        f"  have h1 : {SHORT_YEAR} ≤ yearDays := hy",
        f"  show f < {per_day} * ({be[0]} * yearDays)",
        "  omega",
        "",
        f"theorem especially_grave_gap_is_not_empty : classes.fineGrave + 1 < {esp_gap} := by decide",
        "",
        "/-- Above this sum every unpaid fine for an especially grave crime gives the same",
        "twelve years. -/",
        "theorem especially_grave_fine_is_capped (f yearDays : Nat) (hy : yearDays ≤ longYear)",
        f"    (hf : {esp_cap} < f) : aboveBand perDay (band .especiallyGrave) yearDays f := by",
        f"  have h1 : yearDays ≤ {LONG_YEAR} := hy",
        f"  show {per_day} * ({be[1]} * yearDays) < f",
        "  omega",
        "",
        "/-- The text replaces the unpaid sum. A remainder under this sum gives less than the",
        "lower end of every band. -/",
        "theorem small_remainder_is_below_every_band (u yearDays : Nat) (c : Crime)",
        f"    (hy : shortYear ≤ yearDays) (hu : u < {remainder}) : belowBand perDay (band c) yearDays u := by",
        f"  have h1 : {SHORT_YEAR} ≤ yearDays := hy",
        "  cases c",
        f"  · show u < {per_day} * ({bm[0]} * yearDays)",
        "    omega",
        f"  · show u < {per_day} * ({bg[0]} * yearDays)",
        "    omega",
        f"  · show u < {per_day} * ({be[0]} * yearDays)",
        "    omega",
        "",
        "/-- Sanctions of crimes whose fine can pass `smallFine`, by class. -/",
        "theorem large_fine_is_possible :",
        f"    (sanctions.filter (fun s => largeFor classes smallFine .minor s)).length = {lp['minor']} ∧",
        f"      (sanctions.filter (fun s => largeFor classes smallFine .grave s)).length = {lp['grave']} ∧",
        f"      (sanctions.filter (fun s => largeFor classes smallFine .especiallyGrave s)).length = {lp['especiallyGrave']} := by",
        "  decide",
        "",
        "/-- Of those, sanctions whose highest fine, wholly unpaid, still gives fewer days than",
        "the lower end of the band of its class. -/",
        "theorem whole_fine_is_below_the_band :",
        "    (sanctions.filter (fun s => largeFor classes smallFine .minor s &&",
        f"        surelyBelow perDay (band .minor) s.fineHigh)).length = {wb['minor']} ∧",
        "      (sanctions.filter (fun s => largeFor classes smallFine .grave s &&",
        f"        surelyBelow perDay (band .grave) s.fineHigh)).length = {wb['grave']} ∧",
        "      (sanctions.filter (fun s => largeFor classes smallFine .especiallyGrave s &&",
        f"        surelyBelow perDay (band .especiallyGrave) s.fineHigh)).length = {wb['especiallyGrave']} := by",
        "  decide",
        "",
        "/-- And sanctions whose lowest fine, wholly unpaid, already passes the upper end. -/",
        "theorem lowest_fine_is_above_the_band :",
        "    (sanctions.filter (fun s => largeFor classes smallFine .minor s &&",
        f"        lowSurelyAbove perDay (band .minor) s)).length = {la['minor']} ∧",
        "      (sanctions.filter (fun s => largeFor classes smallFine .grave s &&",
        f"        lowSurelyAbove perDay (band .grave) s)).length = {la['grave']} ∧",
        "      (sanctions.filter (fun s => largeFor classes smallFine .especiallyGrave s &&",
        f"        lowSurelyAbove perDay (band .especiallyGrave) s)).length = {la['especiallyGrave']} := by",
        "  decide",
        "",
        "end CriminalFineReplacement.Generated",
        "",
    ]
    return "\n".join(lines)


def build(corpus: Path, skeleton: Path, check: bool = True) -> dict:
    self_test()
    if git_head(corpus) != CORPUS_COMMIT:
        raise SystemExit("source-of-truth HEAD is not the pinned commit")
    if git_head(skeleton) != SKELETON_COMMIT:
        raise SystemExit("skeleton HEAD is not the pinned commit")
    act = corpus / "acts" / NREG
    meta = json.loads((act / "meta.json").read_text(encoding="utf-8"))
    if sha256(act / "source.htm") != SOURCE_SHA256 or meta["sha256"] != SOURCE_SHA256:
        raise SystemExit("source.htm hash does not match the pin")
    if meta["nreg"] != NREG or meta["edition_date"] != EDITION_DATE:
        raise SystemExit("meta.json does not match the pin")
    text_path = act / "text.md"
    parsed = walk(text_path.read_text(encoding="utf-8").splitlines())
    if parsed["headings"] != EXPECTED_ARTICLES:
        raise ParseError(f"heading count {parsed['headings']}")
    if set(parsed["rules"]) != set(EXPECTED_RULES):
        raise ParseError("a rule line was not reached")
    data = {
        "corpusCommit": CORPUS_COMMIT,
        "skeletonCommit": SKELETON_COMMIT,
        "nreg": NREG,
        "editionDate": EDITION_DATE,
        "sourceSha256": SOURCE_SHA256,
        "textSha256": sha256(text_path),
        "articleCount": parsed["headings"],
        "rules": parsed["rules"],
        "sanctions": parsed["sanctions"],
    }
    data["counts"] = {"rule": len(data["rules"]), "sanction": len(data["sanctions"])}
    check_against_skeleton(list(data["rules"].values()) + data["sanctions"], skeleton)
    data["tallies"] = tallies(data)
    if check:
        check_corpus(data)
    return data


def write_outputs(data: dict) -> None:
    data_path = ROOT / "data" / "fine.json"
    lean_path = ROOT / "CriminalFineReplacement" / "Generated.lean"
    data_path.parent.mkdir(parents=True, exist_ok=True)
    data_path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    lean_path.write_text(emit_lean(data), encoding="utf-8")


def main() -> None:
    corpus = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_CORPUS
    skeleton = Path(sys.argv[2]) if len(sys.argv) > 2 else DEFAULT_SKELETON
    data = build(corpus, skeleton)
    write_outputs(data)
    print(data["counts"])
    print(data["tallies"])


if __name__ == "__main__":
    main()
