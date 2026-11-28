"""Generate the #BuildHybridAI demo-video voiceover with Microsoft neural voices (edge-tts).

Why: the owner asked for a synthetic voiceover. One MP3 per scene keeps the edit flexible
(each scene's audio length sets that scene's on-screen time). Re-run after editing SCENES.

Usage: python -I make_voiceover.py [voice] [v2|v3]   e.g. en-US-AvaNeural v3 (defaults: Ava, v2)
Output: <voice>/ (v2) or <voice>-v3/ (v3) next to this file: NN-scene.mp3 per scene, plus full.mp3.
Fails if edge-tts is not installed or the network is unavailable (it calls Microsoft's TTS service).
"""
import asyncio
import pathlib
import sys

import edge_tts

SCENES = [
    # v2 (2026-11-27): continuous narration matched to the real app recordings; one entry per video scene.
    ("01-hook", "It's two in the morning. She has a question about her body. The internet answers with ads "
                "and guesses, and most apps want her private data in return. She deserves better."),
    ("02-onboarding", "This is femio, an AI-assisted health companion for every stage of her life. "
                      "Setup takes seconds. No account, no email. Her record lives only on her phone."),
    ("03-log", "She just says how she feels. femio turns her words into log entries, right on the phone, "
               "and she checks them before anything is saved."),
    ("04-ask", "She asks a health question. femio reads only the trusted sources it carries, like the CDC, "
               "MedlinePlus and the Office on Women's Health, and quotes them word for word, with every source shown. "
               "If they don't cover it, femio won't guess."),
    ("05-safety", "Safety always comes first. Heavy bleeding with dizziness brings up urgent guidance "
                  "before any AI runs."),
    ("06-hybrid", "Under the hood, Firebase AI Logic runs hybrid inference. On phones with Gemini Nano, "
                  "the AI runs on the device. Cloud boost is off by default. If she turns it on, she sees "
                  "exactly what may leave the phone: a question she approves, or four broad facts. Never her record."),
    ("07-calendar", "Her cycle is shown as honest ranges, never a single certain date."),
    ("08-end", "femio. Private by design, grounded in trusted sources, built with Firebase AI Logic. "
               "AI-assisted women's health that stays hers."),
]
# v3 (2026-11-28): hybrid AI lands in the first 25 s; adds build 8 (Ask chat with attachments, report
# reading, after-visit, charts, mic, translation) and the Cloud boost consent, preview and ledger.
# Claims checked against docs/STATE.md (build 8) and PROGRESS R14.1 (real-phone check, 8.8 s).
SCENES_V3 = [
    ("01-hook", "It's two in the morning. She has a question about her body. Most apps answer with guesses, "
                "and want her private data in return. femio works differently."),
    ("02-hybrid", "femio is built on Firebase AI Logic hybrid inference. Anything that touches her health record "
                  "runs on the phone, with Gemini Nano. Google's cloud model is used only if she turns on Cloud boost, "
                  "and only for what she approves. Safety rules run before any AI, every time."),
    ("03-onboarding", "Setup takes seconds. No account, no email. Her record lives only on her phone."),
    ("04-log", "She says how she feels. femio turns her words into log entries, and she checks them "
               "before anything is saved."),
    ("05-chat", "Ask femio is a chat. She can attach a photo, a scan or a PDF of her lab report. femio reads it, "
                "lists what it found, and offers to check and save it to her record. Then it answers from "
                "trusted sources, with citations."),
    ("06-ask", "Answers come only from the trusted sources femio carries, like the CDC, MedlinePlus and the "
               "Office on Women's Health. If they don't cover it, femio won't guess. She can ask in her own "
               "language: femio translates on the phone, and says so."),
    ("07-report", "Every reading becomes a draft she checks line by line. Nothing is saved until she taps Save. "
                  "Her results then build into charts over time, beside the range printed on her own report."),
    ("08-visit", "After a visit, she just says what the doctor told her. femio turns it into her medicines "
                 "and the next appointment. The microphone works on the phone, and her voice is never recorded."),
    ("09-safety", "Red flags always win. Heavy bleeding with dizziness brings up urgent guidance before any AI runs."),
    ("10-cloud", "No Gemini Nano on her phone? Cloud boost is off by default. She agrees to each purpose separately, "
                 "and before anything leaves the phone, she sees exactly what will be sent, and taps Send herself."),
    ("11-proof", "Every model call is listed in What the AI did, with the exact text that was sent kept as her "
                 "receipt. On a real phone from Google Play, Cloud boost passed its check, with Google's cloud AI "
                 "answering in under nine seconds."),
    ("12-calendar", "And her cycle is shown as honest ranges, never a single certain date."),
    ("13-end", "femio. Private by design, hybrid by choice. AI-assisted women's health that stays hers."),
]
RATE = "+0%"  # slightly slower than default reads as calmer and clearer


async def main(voice: str, version: str = "v2") -> None:
    scenes = SCENES_V3 if version == "v3" else SCENES
    out = pathlib.Path(__file__).parent / (voice + ("-v3" if version == "v3" else ""))
    out.mkdir(exist_ok=True)
    for name, text in scenes:
        await edge_tts.Communicate(text, voice, rate=RATE).save(str(out / f"{name}.mp3"))
    full = " ... ".join(text for _, text in scenes)
    await edge_tts.Communicate(full, voice, rate=RATE).save(str(out / "full.mp3"))
    print(f"wrote {len(scenes) + 1} files to {out}")


if __name__ == "__main__":
    asyncio.run(main(sys.argv[1] if len(sys.argv) > 1 else "en-US-AvaNeural", sys.argv[2] if len(sys.argv) > 2 else "v2"))
