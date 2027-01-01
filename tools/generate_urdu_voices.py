#!/usr/bin/env python3
"""Generate human-like Urdu neural voice clips for Kids Drawing.

Uses Microsoft neural Urdu voices (ur-PK-UzmaNeural female,
ur-PK-AsadNeural male) via edge-tts. These are natural neural voices,
not robotic TTS. Each character gets a distinct pitch/rate so the
five friends sound like themselves. Input text is proper Urdu script
(mirroring the Roman Urdu lines in lib/characters.dart and
lib/stories_data.dart) so pronunciation is correct.

Run with the tts venv:
  ~/workspace/tools/tts-venv/bin/python tools/generate_urdu_voices.py
"""
import asyncio
import os
import ssl
from pathlib import Path

import aiohttp
import edge_tts

# This environment's egress proxy needs its CA for the websocket.
_ctx = ssl.create_default_context()
_ctx.load_verify_locations(cafile="/run/hatch/egress-tls/ca-bundle.pem")
_orig_ws_connect = aiohttp.ClientSession.ws_connect


def _ws_connect(self, *args, **kwargs):
    kwargs["ssl"] = _ctx
    return _orig_ws_connect(self, *args, **kwargs)


aiohttp.ClientSession.ws_connect = _ws_connect

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "audio" / "voices_ur"

# character -> (voice, rate, pitch)
VOICES = {
    "noor": ("ur-PK-UzmaNeural", "-5%", "+0Hz"),    # calm guide
    "coco": ("ur-PK-UzmaNeural", "+8%", "+40Hz"),   # bright parrot
    "bobo": ("ur-PK-AsadNeural", "-8%", "-20Hz"),   # gentle bear
    "zimal": ("ur-PK-UzmaNeural", "+0%", "+25Hz"),  # cheerful girl
    "haroon": ("ur-PK-AsadNeural", "+3%", "+20Hz"),  # curious boy
}

LINES = {
    "noor": {
        "greeting": "السلام علیکم! میں نور ہوں۔ چلو، رنگ بھرتے ہیں!",
        "praise1": "واہ! پہلی لکیر بن گئی۔ شاباش!",
        "praise2": "بہت خوب! آرام سے، رنگ تمہارا دوست ہے۔",
        "praise3": "شاباش! تم نے مکمل کر لیا۔ مجھے تم پر فخر ہے!",
        "encourage": "کوئی بات نہیں۔ غلطی سے سیکھتے ہیں۔ آرام سے دوبارہ کوشش کرو۔",
        "goodbye": "آنکھوں کو آرام دیں، پانی پیئیں، اور اپنی ڈرائنگ امی ابو کو دکھائیں!",
        "story1_p1": "ایک خاموش شام، نور نے دیکھا کہ ایک چھوٹا سا ستارہ آم کے درخت کے پیچھے گر گیا۔",
        "story1_p2": "ستارہ چھوٹا سا اور شرمیلا تھا۔ نور نے کہا، فکر نہ کرو، میں تمہاری مدد کروں گی۔",
        "story1_p3": "وہ دریا کے پاس سے گزرے، جہاں مچھلیاں چاندی جیسی روشنی میں ناچ رہی تھیں۔",
        "story1_p4": "بوبو بھالو نے انہیں مضبوط بانس کی بنی ہوئی سیڑھی دی۔",
        "story1_p5": "نور اوپر، اوپر، اوپر چڑھتی گئی، اور ستارے کو واپس آسمان میں رکھ دیا۔",
        "story1_p6": "ستارے نے چمک کر شکریہ کہا، اور نور گھر تک مسکراتی رہی۔",
    },
    "coco": {
        "greeting": "میں کوکو! میرے ساتھ بولو: لال — ریڈ!",
        "praise1": "بہت خوب بولا! شاباش!",
        "praise2": "واہ واہ! کتنی رنگین تصویر ہے!",
        "praise3": "تم تو رنگوں کے سپر اسٹار ہو!",
        "encourage": "دوبارہ کوشش کرو دوست۔ کوکو کو تم پر بھروسہ ہے!",
        "goodbye": "اللہ حافظ! آنکھوں کو آرام دو اور جلد واپس آؤ!",
    },
    "bobo": {
        "greeting": "میں بوبو! ایک، دو، تین… ہم ساتھ گنتے ہیں۔",
        "praise1": "تم نے صحیح گنا! شاباش!",
        "praise2": "میرے ہوشیار آرٹسٹ کے لیے بڑی سی جھپی!",
        "praise3": "شکلیں، نمبر اور رنگ — تم سب کر سکتے ہو!",
        "encourage": "آرام آرام سے۔ بوبو تمہارے ساتھ ہے۔",
        "goodbye": "تھوڑا آرام کر لو۔ اپنی ڈرائنگ گھر والوں کو دکھاؤ!",
    },
    "zimal": {
        "greeting": "میں زمل! چلو، مل کر بناتے ہیں!",
        "praise1": "کتنا پیارا ہے! تمہارا دل بھی پیارا اور دماغ بھی تیز ہے۔",
        "praise2": "اپنے رنگ میرے ساتھ بانٹنے کا شکریہ!",
        "praise3": "تم نے کر دکھایا! سپر اسٹار، جھک کر سلام کرو!",
        "encourage": "رک جانا ٹھیک ہے۔ مدد مانگو، پھر دوبارہ کوشش کرو۔",
        "goodbye": "مہربانی کر کے آنکھوں کو آرام دو۔ میں یہیں انتظار کروں گی۔",
        "story3_p1": "زمل کے گھر کے پیچھے ایک ایسا باغ تھا جو کسی نے نہیں دیکھا تھا۔",
        "story3_p2": "پھولوں جیسے پروں والی ایک ننھی پری گلابوں کو پانی دے رہی تھی۔",
        "story3_p3": "پری نے کہا، رنگ پھولوں کو خوش کرتے ہیں۔ کیا تم مدد کرو گی؟",
        "story3_p4": "زمل نے گلِ لالہ کو گلابی، پیلا اور جامنی رنگا۔",
        "story3_p5": "تتلیاں ناچتی ہوئی آئیں، اور باغ گانے لگا۔",
        "story3_p6": "اب ہر شام، زمل اپنی دوست کے لیے ایک اور پھول رنگتی ہے۔",
    },
    "haroon": {
        "greeting": "میں ہارون! چلو، کوشش کر کے دیکھتے ہیں!",
        "praise1": "واہ! تم نے خود ڈھونڈ لیا!",
        "praise2": "زبردست خیال! اب آگے کیا ڈھونڈیں؟",
        "praise3": "مشن مکمل، کیپٹن آرٹسٹ!",
        "encourage": "ہر کھوجی دوبارہ کوشش کرتا ہے۔ تم کر سکتے ہو!",
        "goodbye": "آرام کا وقت، کھوجی۔ اپنی کھوج امی ابو کو دکھاؤ!",
        "story2_p1": "ہارون نے ڈبوں، بوتلوں اور بڑے خوابوں سے ایک راکٹ بنایا۔",
        "story2_p2": "زمل نے اسے قوسِ قزح کے ہر رنگ سے رنگا۔",
        "story2_p3": "کوکو نے الٹی گنتی گنی۔ تین، دو، ایک، اڑان بھرو!",
        "story2_p4": "وہ ان بادلوں کے پاس سے اڑے جو بڑھیا کے بال جیسے لگتے تھے۔",
        "story2_p5": "چاند پر انہوں نے جھنڈا لگایا اور گرم پراٹھے بانٹ کر کھائے۔",
        "story2_p6": "گھر واپس آ کر ہارون نے کہا، کل ہم پوری کائنات کی تصویر بنائیں گے۔",
    },
}

COLOURS_UR = {
    "colour_red": "لال",
    "colour_orange": "نارنگی",
    "colour_yellow": "پیلا",
    "colour_green": "ہرا",
    "colour_blue": "نیلا",
    "colour_purple": "جامنی",
    "colour_pink": "گلابی",
    "colour_brown": "بھورا",
    "colour_black": "کالا",
    "colour_sky": "آسمانی",
    "colour_lightgreen": "ہلکا ہرا",
    "colour_peach": "آڑو",
}
for _char in ("noor", "coco"):
    for _key, _name in COLOURS_UR.items():
        LINES[_char][_key] = f"یہ {_name} رنگ ہے۔ شاباش!"


async def synth(sem, char, key, text):
    voice, rate, pitch = VOICES[char]
    out = OUT / char / f"{key}.mp3"
    out.parent.mkdir(parents=True, exist_ok=True)
    async with sem:
        for attempt in range(3):
            try:
                c = edge_tts.Communicate(
                    text, voice, rate=rate, pitch=pitch,
                    proxy=os.environ.get("https_proxy"),
                )
                await c.save(str(out))
                if out.stat().st_size > 3000:
                    print(f"OK {char}/{key} {out.stat().st_size}")
                    return
                raise RuntimeError("clip too small")
            except Exception as e:  # noqa: BLE001
                print(f"retry {char}/{key} attempt {attempt}: {e}")
                await asyncio.sleep(2 * (attempt + 1))
    raise RuntimeError(f"failed {char}/{key}")


async def main():
    sem = asyncio.Semaphore(4)
    jobs = [
        synth(sem, char, key, text)
        for char, lines in LINES.items()
        for key, text in lines.items()
    ]
    print(f"generating {len(jobs)} Urdu clips")
    await asyncio.gather(*jobs)
    # Manifest
    rows = [
        "# Urdu voice clips — manifest",
        "",
        "Human-like Microsoft neural Urdu voices (not robotic TTS),",
        "generated with `tools/generate_urdu_voices.py`. Each character",
        "has a distinct voice/pitch/rate. English clips remain under",
        "`assets/audio/voices/`; Urdu clips mirror them exactly under",
        "`assets/audio/voices_ur/`.",
        "",
        "| File | Voice | Rate | Pitch | Urdu script text |",
        "|---|---|---|---|---|",
    ]
    for char in ("noor", "coco", "bobo", "zimal", "haroon"):
        voice, rate, pitch = VOICES[char]
        for key in sorted(LINES[char]):
            rows.append(
                f"| voices_ur/{char}/{key}.mp3 | {voice} | {rate} | "
                f"{pitch} | {LINES[char][key]} |"
            )
    (ROOT / "docs" / "urdu-voice-clips.md").write_text(
        "\n".join(rows) + "\n", encoding="utf-8"
    )
    print("manifest written")


if __name__ == "__main__":
    asyncio.run(main())
