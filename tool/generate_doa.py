"""Builds lib/features/daily_prayers/data/doa_data.dart from the owner's doc.

Input:  tool/doa_source.txt  (plain text of the Google Doc "Daftar Doa Labbaik")
Output: lib/features/daily_prayers/data/doa_data.dart

Run from the project root:  python tool/generate_doa.py

The owner's text is not retyped. Changes: the OVERRIDES below (asked for by the
owner on 2026-12-21), the Latin of Al-Ikhlas / Al-Falaq / An-Nas (the doc has
none; written by Claude, needs PAI teacher review), plus a space
a soft line break (kept as a new line) between the basmalah and "Qul" in the three surahs.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "tool" / "doa_source.txt"
OUT = ROOT / "lib" / "features" / "daily_prayers" / "data" / "doa_data.dart"

ARABIC = re.compile(r"[\u0600-\u06FF]")
BISMILLAH = "بِسْمِ اللَّهِ"

# Latin for the three surahs. The doc has none; this is standard Indonesian
# (Kemenag-style) transliteration, to be checked by the PAI teacher.
LATIN_SURAH = {
    "Ikhlas": "Bismillāhir-raḥmānir-raḥīm. Qul huwallāhu aḥad. Allāhuṣ-ṣamad. "
    "Lam yalid wa lam yūlad. Wa lam yakul lahū kufuwan aḥad.",
    "Falaq": "Bismillāhir-raḥmānir-raḥīm. Qul a'ūżu birabbil-falaq. Min syarri mā "
    "khalaq. Wa min syarri gāsiqin iżā waqab. Wa min syarrin-naffāṡāti fil-'uqad. "
    "Wa min syarri ḥāsidin iżā ḥasad.",
    "Nas": "Bismillāhir-raḥmānir-raḥīm. Qul a'ūżu birabbin-nās. Malikin-nās. "
    "Ilāhin-nās. Min syarril-waswāsil-khannās. Allażī yuwaswisu fī ṣudūrin-nās. "
    "Minal-jinnati wan-nās.",
}

# (category id, title, subtitle, icon, tone, doa numbers)
CATEGORIES = [
    ("tidur", "Tidur & Bangun", "Sebelum dan sesudah tidur", "bedtime_outlined", "lilac", [1, 2, 41]),
    ("harian", "Kebiasaan Harian", "Toilet, makan, pakaian, bercermin", "home_outlined", "mint", [3, 4, 6, 7, 8, 9, 10]),
    ("bepergian", "Bepergian & Keluar Rumah", "Rumah, kendaraan, pasar, tempat baru", "commute_outlined", "sky", [11, 12, 15, 46]),
    ("ibadah", "Ibadah & Salat", "Wudu, masjid, puasa, salat sunah", "mosque_outlined", "sand", [5, 13, 14, 16, 18, 19, 20, 21, 22]),
    ("ilmu", "Ilmu, Rezeki & Iman", "Ilmu bermanfaat, rezeki halal, iman", "menu_book_outlined", "sky", [23, 36, 37, 38, 40, 44]),
    ("kesulitan", "Kesulitan & Perlindungan", "Kesedihan, rasa takut, marah, musibah", "shield_outlined", "rose", [17, 24, 25, 26, 28, 29, 30, 31, 42, 43, 45, 47, 48]),
    ("ampunan", "Ampunan & Kasih Sayang", "Ampunan, cinta, pujian", "favorite_border", "rose", [27, 32, 33, 34, 35, 39]),
    ("sakit", "Sakit & Kematian", "Doa orang sakit dan untuk jenazah", "healing_outlined", "mint", [49, 50, 51, 52, 53]),
]

TITLE_FIXES = {
    "Ta’awudz": "Ta'awudz",
    "Ayat Kursi": "Ayat Kursi",
    "Surah Al-Ikhlas": "Surah Al-Ikhlas",
    "Surah Al Falaq": "Surah Al-Falaq",
    "Surah An Nas": "Surah An-Nas",
    "Sayyidul Istighfar": "Sayyidul Istighfar",
}

QURAN_REF = re.compile(r"^\(([A-Z][\w\-' ]+ \[\d+\]: [\d\-]+)\)\.?$")
QURAN_TAIL = re.compile(r"\(([A-Z][\w\-' ]+ \[\d+\]: [\d\-]+)\)\.?$")


def dart(s):
    s = s.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$")
    return "'" + s.replace("\n", "\\n") + "'"


def opt(s):
    return "null" if s is None else dart(s)


def clean(s):
    return s.strip().replace("\u00a0", " ").replace("\x0b", "\n")


def parse_doa_harian(lines):
    out, cur = {}, None
    head = re.compile(r"^(?:\[HEADING_2\]\s*)?(\d+)\.\s+(.+)$")
    mode = None
    for raw in lines:
        line = clean(raw)
        if not line:
            continue
        m = head.match(line)
        if m:
            cur = {"n": int(m.group(1)), "title": m.group(2), "arabic": None,
                   "latin": None, "translation": [], "source": None, "note": []}
            out[cur["n"]] = cur
            mode = None
            continue
        if cur is None:
            continue
        if line.startswith("Latin:"):
            cur["latin"] = line[6:].strip()
            mode = "latin"
        elif line.startswith("Artinya:"):
            cur["translation"].append(line[8:].strip())
            mode = "tr"
        elif line.startswith("Keterangan:"):
            cur["note"].append(line[11:].strip())
            mode = "note"
        elif line.startswith("(") and mode in ("tr", "latin"):
            cur["source"] = line[1:-1].strip() if line.endswith(")") else line
            mode = "src"
        elif ARABIC.search(line) and cur["arabic"] is None:
            cur["arabic"] = line
        elif mode == "tr":
            cur["translation"].append(line)
        elif mode == "note":
            cur["note"].append(line)
    return out


def parse_dzikir(lines, prefix):
    head = re.compile(r"^(?:[ivx]+\.\s*)?Membaca\s+(.+)$")
    idx = [i for i, l in enumerate(lines)
           if head.match(clean(l)) and i + 1 < len(lines)
           and clean(lines[i + 1]).startswith("Dibaca")]
    items = []
    for k, i in enumerate(idx):
        end = idx[k + 1] if k + 1 < len(idx) else len(lines)
        blk = [clean(l) for l in lines[i:end] if clean(l)]
        what = head.match(blk[0]).group(1)
        rep = re.search(r"\d+x.*", blk[1])
        repeat = rep.group(0).strip() if rep else None
        rest = blk[2:]
        ai = next(j for j, l in enumerate(rest) if ARABIC.search(l))
        arabic = rest[ai]
        after = rest[ai + 1:]
        latin = None
        if not re.match(r"^[“\"‘']|^Dengan nama", after[0]):
            latin = after.pop(0)
        translation = after.pop(0)
        sources, notes, book = [], [], None
        quran = QURAN_TAIL.search(translation)
        if quran:
            sources.append(quran.group(1))
            translation = translation[: quran.start()].rstrip()
        translation = re.sub(r"^[“\"](.*?)[”\"]$", r"\1", translation)
        for l in after:
            if l.startswith("Sumber:"):
                if "Hisnul Muslim" in l:
                    book = "Hisnul Muslim"
            elif QURAN_REF.match(l):
                sources.append(QURAN_REF.match(l).group(1))
            elif re.match(r"^\(?HR\.", l):
                ref = l.rstrip(".")
                if ref.count(")") > ref.count("("):
                    ref = ref.rstrip(")")
                sources.append(ref)
            else:
                notes.append(l)
        if not sources and book:
            sources.append(book)
        title = TITLE_FIXES.get(what)
        if title is None:
            kind = "Doa" if what == "Doa" else "Dzikir"
            title = f"{kind} {'pagi' if prefix == 'pagi' else 'petang'} ke-{k + 1}"
        if title.startswith("Surah"):
            if latin is None:
                latin = LATIN_SURAH[title.split()[-1].split("-")[-1]]
        items.append({
            "id": f"{prefix}-{k + 1}", "title": title, "arabic": arabic,
            "latin": latin, "translation": translation,
            "source": " · ".join(sources) or None,
            "note": "\n".join(notes) or None, "repeat": repeat,
        })
    return items


def doa_expr(d):
    return (
        "Doa(id: %s, title: %s, arabic: %s, latin: %s, translation: %s, "
        "source: %s, note: %s, repeat: %s)"
        % (dart(d["id"]), dart(d["title"]), dart(d["arabic"]), dart(d["latin"]),
           dart(d["translation"]), opt(d.get("source")), opt(d.get("note")),
           opt(d.get("repeat")))
    )


def main():
    text = SRC.read_text(encoding="utf-8").split("\n")
    k0 = next(i for i, l in enumerate(text) if l.startswith("=== TAB: KUMPULAN"))
    d0 = next(i for i, l in enumerate(text) if l.startswith("=== TAB: DZIKIR"))
    harian = parse_doa_harian(text[k0:])
    dz = text[d0:k0]
    p0 = next(i for i, l in enumerate(dz) if l.strip().lower().endswith("dzikir petang"))
    pagi = parse_dzikir(dz[:p0], "pagi")
    petang = parse_dzikir(dz[p0:], "petang")

    # Owner's corrections, 2026-12-21.
    toilet = harian[3]
    toilet["arabic"] = f"{BISMILLAH} {toilet['arabic']}"
    toilet["latin"] = f"Bismillah, {toilet['latin']}"
    masjid = harian[13]
    masjid["arabic"] = f"{BISMILLAH}، {masjid['arabic']}"
    masjid["latin"] = f"Bismillah, {masjid['latin']}"
    masjid["translation"] = [
        "Dengan nama Allah. Aku berlindung kepada Allah Yang Maha Agung, kepada "
        "wajah-Nya Yang Mulia, dan kepada kekuasaan-Nya yang abadi, dari setan "
        "yang terkutuk."
    ]

    cats = []
    seen = set()
    for cid, title, sub, icon, tone, nums in CATEGORIES:
        items = []
        for n in nums:
            h = harian[n]
            seen.add(n)
            items.append({
                "id": f"doa-{n}", "title": re.sub(r"^Doa\s+", "Doa ", h["title"]),
                "arabic": h["arabic"], "latin": h["latin"],
                "translation": "\n".join(h["translation"]),
                "source": h["source"], "note": "\n".join(h["note"]) or None,
            })
        cats.append((cid, title, sub, icon, tone, items))
    missing = set(harian) - seen
    if missing:
        sys.exit(f"Doa not in any category: {sorted(missing)}")
    dzikir_cats = [
        ("pagi", "Dzikir Pagi", "Dibaca setelah subuh", "light_mode_outlined", "sand", pagi),
        ("petang", "Dzikir Petang", "Dibaca setelah asar", "nights_stay_outlined", "sky", petang),
    ]

    for cid, _, _, _, _, items in cats + dzikir_cats:
        for it in items:
            if not it["latin"] or not it["arabic"] or not it["translation"]:
                sys.exit(f"Incomplete entry {it['id']}")

    o = [
        "// GENERATED by tool/generate_doa.py from tool/doa_source.txt.",
        "// Do not edit by hand: change the source text and run the script again.",
        "",
        "import 'package:material_ui/material_ui.dart';",
        "",
        "import '../../../core/theme/app_colors.dart';",
        "import '../domain/doa.dart';",
        "",
    ]

    def emit(name, doc, group):
        o.append(doc)
        o.append(f"const List<DoaCategory> {name} = [")
        for cid, title, sub, icon, tone, items in group:
            o.append("  DoaCategory(")
            o.append(f"    id: {dart(cid)},")
            o.append(f"    title: {dart(title)},")
            o.append(f"    subtitle: {dart(sub)},")
            o.append(f"    icon: Icons.{icon},")
            o.append(f"    tone: AppTone.{tone},")
            o.append("    items: [")
            for it in items:
                o.append("      " + doa_expr(it) + ",")
            o.append("    ],")
            o.append("  ),")
        o.append("];")
        o.append("")

    emit("doaCategories", "/// The doa harian categories (Ibadah > Doa Harian).", cats)
    emit("dzikirCategories", "/// Dzikir pagi and petang (Ibadah > Dzikir dan Tasbih).", dzikir_cats)
    o += [
        "/// Every doa and dzikir, in category order.",
        "List<Doa> allDoa() => [",
        "  for (final c in [...doaCategories, ...dzikirCategories]) ...c.items,",
        "];",
        "",
        "/// The doa with this id, or null.",
        "Doa? findDoa(String id) {",
        "  for (final doa in allDoa()) {",
        "    if (doa.id == id) return doa;",
        "  }",
        "  return null;",
        "}",
        "",
        "/// The category with this id (in either list), or null.",
        "DoaCategory? findDoaCategory(String id) {",
        "  for (final c in [...doaCategories, ...dzikirCategories]) {",
        "    if (c.id == id) return c;",
        "  }",
        "  return null;",
        "}",
        "",
    ]
    OUT.write_text("\n".join(o), encoding="utf-8")
    print("wrote", OUT, [(c[0], len(c[5])) for c in cats + dzikir_cats])


main()
