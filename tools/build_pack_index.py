#!/usr/bin/env python3
"""Builds the language-store index (assets/packs/index.json).

Downloadable sample packs are authored in tools/packs/*.json. This script
validates them, writes a compact copy to assets/packs/catalog/ (the offline
"server" the bundled index points at via `asset:` URLs) and records each
file's sha256 + size in the index, so the app verifies exactly the bytes it
downloads. The same index shape can be hosted remotely and pointed at with
`--dart-define=PACK_INDEX_URL=https://…/index.json` (relative `url`s resolve
against the index URL).

Usage:  python3 tools/build_pack_index.py
"""
import hashlib
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "tools" / "packs"
OUT_DIR = ROOT / "assets" / "packs" / "catalog"
INDEX = ROOT / "assets" / "packs" / "index.json"

# Store presentation that does not belong in the pack file itself.
GLYPHS = {"ml": "മ", "hi": "ह", "ta": "த", "es": "Ñ", "fr": "Ç"}
NAMES = {"ml": "Malayalam", "hi": "Hindi", "ta": "Tamil", "es": "Spanish", "fr": "French"}

# Planned packs: listed so the store shows what is coming; no source yet.
COMING_SOON = [
    {"id": "ta-core", "name": "Tamil", "targetLang": "ta", "words": 1000},
    {"id": "es-core", "name": "Spanish", "targetLang": "es", "words": 1000},
    {"id": "fr-core", "name": "French", "targetLang": "fr", "words": 1000},
]


def check(pack: dict, path: pathlib.Path) -> None:
    meta, cards = pack["pack"], pack["cards"]
    assert meta["license"], f"{path}: every pack needs a license"
    assert meta["cardCount"] == len(cards), f"{path}: cardCount {meta['cardCount']} != {len(cards)}"
    ids = [c["id"] for c in cards]
    assert len(ids) == len(set(ids)), f"{path}: duplicate card ids"
    for c in cards:
        assert c["front"].strip() and c["meanings"].get("en"), f"{path}: card {c['id']} needs front + en meaning"
        assert c.get("audioMode", "enhances") != "needs" or c.get("silentVariant"), f"{path}: card {c['id']}"


def entry_for(meta: dict, **extra) -> dict:
    lang = meta["targetLang"]
    return {
        "id": meta["id"],
        "name": NAMES.get(lang, meta["name"]),
        "title": meta["name"],
        "targetLang": lang,
        "glyph": GLYPHS.get(lang, meta["name"][:1]),
        "words": meta["cardCount"],
        "version": meta["version"],
        "license": meta["license"],
        "attribution": meta.get("attribution", ""),
        "audioIncluded": meta.get("audioIncluded", False),
        **extra,
    }


def main() -> None:
    ml = json.loads((ROOT / "assets" / "packs" / "ml-core.json").read_text(encoding="utf-8"))
    entries = [
        entry_for(
            ml["pack"],
            bundled="assets/packs/ml-core.json",
            sizeBytes=(ROOT / "assets" / "packs" / "ml-core.json").stat().st_size,
            attribution=ml["pack"].get("attribution", "Mozhi contributors; meanings cross-checked with Wiktionary (CC-BY-SA)"),
        )
    ]
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for path in sorted(SRC.glob("*.json")):
        pack = json.loads(path.read_text(encoding="utf-8"))
        check(pack, path)
        data = json.dumps(pack, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        out = OUT_DIR / path.name
        out.write_bytes(data)
        entries.append(
            entry_for(
                pack["pack"],
                url=f"asset:assets/packs/catalog/{path.name}",
                sha256=hashlib.sha256(data).hexdigest(),
                sizeBytes=len(data),
            )
        )
    for c in COMING_SOON:
        entries.append({**c, "glyph": GLYPHS[c["targetLang"]]})
    INDEX.write_text(json.dumps({"version": 1, "packs": entries}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {INDEX.relative_to(ROOT)} with {len(entries)} packs")


if __name__ == "__main__":
    main()
