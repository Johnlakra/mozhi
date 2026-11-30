#!/usr/bin/env python3
"""Pre-generate pronunciation clips for a pack with Sarvam TTS.

These become the "cached clip" layer — best quality, fully offline, instant.
Run once per pack, then commit the clips (or host them for download).

  export SARVAM_API_KEY=...            # never commit this
  python3 tools/generate_audio.py                       # all cards
  python3 tools/generate_audio.py --limit 20            # try a few first
  python3 tools/generate_audio.py --speaker kavitha --model bulbul:v3

Writes assets/packs/<card.audio> (e.g. assets/packs/ml/audio/0001.wav) and
marks the pack "audioIncluded": true. Skips files that already exist.
Remember to list the audio folder under `flutter: assets:` in pubspec.yaml.
"""
import argparse
import base64
import json
import os
import pathlib
import sys
import time
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[1]
ENDPOINT = "https://api.sarvam.ai/text-to-speech"


def speakable(text: str) -> str:
    # strip learning scaffolding like "[…]" and "___" so the voice reads naturally
    return text.replace("___", "").replace("[സ്ഥലം]", "കട").replace("·", ",").strip()


def synth(text, lang, speaker, model, key):
    body = json.dumps({
        "text": text,
        "target_language_code": lang,
        "speaker": speaker,
        "model": model,
    }).encode("utf-8")
    req = urllib.request.Request(ENDPOINT, data=body, method="POST", headers={
        "api-subscription-key": key,
        "Content-Type": "application/json",
    })
    with urllib.request.urlopen(req, timeout=30) as r:
        data = json.loads(r.read().decode("utf-8"))
    return base64.b64decode("".join(data.get("audios", [])))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pack", default="assets/packs/ml-core.json")
    ap.add_argument("--lang", default="ml-IN")
    ap.add_argument("--speaker", default=os.environ.get("SARVAM_SPEAKER", "kavitha"))
    ap.add_argument("--model", default=os.environ.get("SARVAM_MODEL", "bulbul:v3"))
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args()

    key = os.environ.get("SARVAM_API_KEY")
    if not key:
        sys.exit("Set SARVAM_API_KEY first (export SARVAM_API_KEY=...).")

    pack_path = ROOT / args.pack
    pack = json.loads(pack_path.read_text(encoding="utf-8"))
    made = skipped = failed = 0
    for i, card in enumerate(pack["cards"]):
        if args.limit and made >= args.limit:
            break
        rel = card.get("audio")
        if not rel or card.get("audioMode") == "ignores":
            continue
        out = ROOT / "assets" / "packs" / rel
        if out.exists():
            skipped += 1
            continue
        try:
            audio = synth(speakable(card["front"]), args.lang, args.speaker, args.model, key)
            out.parent.mkdir(parents=True, exist_ok=True)
            out.write_bytes(audio)
            made += 1
            print(f"[{i+1}/{len(pack['cards'])}] {card['front']} -> {rel}")
            time.sleep(0.25)  # be gentle with rate limits
        except Exception as e:  # keep going; a missing clip just falls back to TTS
            failed += 1
            print(f"  ! {card['front']}: {e}")

    pack["pack"]["audioIncluded"] = made + skipped > 0
    pack_path.write_text(json.dumps(pack, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"done: {made} new, {skipped} existing, {failed} failed")


if __name__ == "__main__":
    main()
