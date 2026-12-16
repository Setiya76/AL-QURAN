import json, urllib.request, pathlib

BASE = "https://api.alquran.cloud/v1"

def get(path):
    req = urllib.request.Request(BASE + path, headers={"User-Agent": "AL-QURAN-DIGITAL/1.0"})
    with urllib.request.urlopen(req, timeout=90) as r:
        obj = json.load(r)
    if obj.get("code") != 200:
        raise RuntimeError("API gagal: " + path)
    return obj["data"]

arabic = get("/quran/quran-uthmani")
latin = get("/quran/en.transliteration")
indo = get("/quran/id.indonesian")
audio = get("/quran/ar.alafasy")

def by_surah(data):
    return {s["number"]: s for s in data["surahs"]}

maps = [by_surah(x) for x in (arabic, latin, indo, audio)]
if any(len(m) != 114 for m in maps):
    raise RuntimeError("Validasi gagal: jumlah surah bukan 114")

result = {"source": "AlQuran Cloud API", "surahs": []}
total = 0
for n in range(1, 115):
    a, l, t, au = [m[n] for m in maps]
    ayah_lists = [a["ayahs"], l["ayahs"], t["ayahs"], au["ayahs"]]
    if len({len(items) for items in ayah_lists}) != 1:
        raise RuntimeError("Jumlah ayat antar-edisi tidak cocok pada surah " + str(n))

    verses = []
    for x, y, z, w in zip(*ayah_lists):
        nums = [item.get("numberInSurah") for item in (x, y, z, w)]
        if len(set(nums)) != 1:
            raise RuntimeError("Nomor ayat tidak cocok pada surah " + str(n))
        if not x.get("text") or not y.get("text") or not z.get("text") or not w.get("audio"):
            raise RuntimeError("Data teks/audio kosong pada surah " + str(n) + " ayat " + str(nums[0]))
        verses.append({
            "numberInSurah": x["numberInSurah"],
            "arabic": x["text"],
            "latin": y["text"],
            "translation": z["text"],
            "audio": w["audio"]
        })

    result["surahs"].append({
        "number": n,
        "name": a["name"],
        "englishName": a.get("englishName", a["name"]),
        "numberOfAyahs": len(verses),
        "revelationType": a.get("revelationType", "Unknown"),
        "ayahs": verses
    })
    total += len(verses)

if total != 6236:
    raise RuntimeError("Validasi gagal: total ayat " + str(total) + ", seharusnya 6236")

pathlib.Path("assets").mkdir(exist_ok=True)
pathlib.Path("assets/quran.json").write_text(json.dumps(result, ensure_ascii=False), encoding="utf-8")
print("VALID: 114 surah, 6236 ayat; Arab, transliterasi, terjemahan, URL audio.")
