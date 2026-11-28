"""Scene lists for the #BuildHybridAI demo video, read by build_video.py.

Why: the engine (build_video.py) and the edit (which card, which footage, which label) change for different
reasons. Each scene id matches a voiceover file and a narration entry in ../voiceover/make_voiceover.py.

Scene keys: kind (hook | app | diagram | end); clip (a real recording in recordings/) or stills (app screens
rendered from the code, shown as a slideshow); skip (seconds to drop from the clip start); badge ("real" or
"demo", the honesty label on the card); kicker, title, chips or flow (the headline card).
"""
import pathlib

_SHOTS = pathlib.Path(__file__).resolve().parents[3] / "testing-results"


def _shot(rel: str) -> pathlib.Path:
    """A rendered app screen (390x844 logical, synthetic data) from a dated testing-results folder."""
    return _SHOTS / rel


V2 = [
    ("01-hook", {"kind": "hook"}),
    ("02-onboarding", {"kind": "app", "clip": "01-onboarding", "skip": 0.5, "kicker": "Every stage of her life",
                       "title": "Set up in seconds", "chips": ["No account", "No email", "Record stays on her phone"]}),
    ("03-log", {"kind": "app", "clip": "02-log", "skip": 0.5, "kicker": "AI on the phone",
                "title": "Say it in<br>your words", "chips": ["Words → log entries", "She confirms before saving"]}),
    ("04-ask", {"kind": "app", "clip": "03-ask", "skip": 2.0, "kicker": "Grounded, never guessed",
                "title": "Ask femio", "chips": ["CDC", "MedlinePlus", "Office on Women's Health", "Quoted word for word"]}),
    ("05-safety", {"kind": "app", "clip": "04-safety", "skip": 0.5, "kicker": "Rules before AI",
                   "title": "Safety first", "chips": ["Red flags answer first", "Urgent guidance, cited"]}),
    ("06-hybrid", {"kind": "app", "clip": "05-assistant", "skip": 0.5, "kicker": "Firebase AI Logic",
                   "title": "Hybrid AI,<br>her choice", "flow": True}),
    ("07-calendar", {"kind": "app", "clip": "06-calendar", "skip": 0.3, "kicker": "Honest predictions",
                     "title": "Ranges,<br>not promises", "chips": ["Confidence shown", "No 'late' counter"]}),
    ("08-end", {"kind": "end"}),
]

# v3 (2026-11-28): the hybrid split by 0:30; build-8 features as rendered screens, labelled "Demo, scripted"
# because the chat, report reading and Nano are not yet recorded on a real phone (PROGRESS R14.1).
V3 = [
    ("01-hook", {"kind": "hook"}),
    ("02-hybrid", {"kind": "diagram"}),
    ("03-onboarding", {"kind": "app", "clip": "01-onboarding", "skip": 0.5, "badge": "real",
                       "kicker": "Every stage of her life", "title": "Set up in seconds",
                       "chips": ["No account", "No email", "Record stays on her phone"]}),
    ("04-log", {"kind": "app", "clip": "02-log", "skip": 0.5, "badge": "real", "kicker": "Say it",
                "title": "Her words,<br>logged", "chips": ["Words → log entries", "She confirms before saving"]}),
    ("05-chat", {"kind": "app", "badge": "demo", "kicker": "New · Ask femio chat", "title": "Attach a<br>lab report",
                 "chips": ["Photo · camera · PDF", "Read on the phone", "Check and save", "Cited answer"],
                 "stills": [_shot("2026-11-28-r16-ask-chat/en_light_empty.png"),
                            _shot("2026-11-28-r16-ask-chat/en_light_photo_answer.png")]}),
    ("06-ask", {"kind": "app", "clip": "03-ask", "skip": 2.0, "badge": "real", "kicker": "Grounded, never guessed",
                "title": "Trusted<br>sources only", "chips": ["CDC", "MedlinePlus", "Office on Women's Health",
                                                             "On-phone translation"]}),
    ("07-report", {"kind": "app", "badge": "demo", "kicker": "New · Read a report", "title": "Checked,<br>then charted",
                   "chips": ["Draft she checks", "Nothing saved until Save", "Her report's own range"],
                   "stills": [_shot("2026-11-28-r11-scan/scan_draft_en_light.png"),
                              _shot("2026-11-28-r11-charts/charts_labs_en_light.png")]}),
    ("08-visit", {"kind": "app", "badge": "demo", "kicker": "New · After a visit", "title": "The doctor's words,<br>organised",
                  "chips": ["Medicines", "Next appointment", "Mic on the phone", "Voice never recorded"],
                  "stills": [_shot("2026-11-28-r11-scan/after_visit_en_light.png")]}),
    ("09-safety", {"kind": "app", "clip": "04-safety", "skip": 0.5, "badge": "real", "kicker": "Rules before AI",
                   "title": "Red flags<br>always win", "chips": ["Urgent guidance first", "Cited to ACOG"]}),
    ("10-cloud", {"kind": "app", "badge": "demo", "kicker": "Cloud boost · opt-in", "title": "She sees what<br>leaves the phone",
                  "chips": ["Off by default", "Consent per purpose", "Exact text previewed", "She taps Send"],
                  "stills": [_shot("2026-11-28-r15-cloud-reading/wizard_records_en_light.png"),
                             _shot("2026-11-28-r15-cloud-reading/preview_words_en_light.png")]}),
    ("11-proof", {"kind": "app", "badge": "demo", "kicker": "Proof, not promises", "title": "What the AI did",
                  "chips": ["Every model call listed", "Exact text kept as receipt",
                            "Real phone, 28 Nov: cloud check 8.8 s"],
                  "stills": [_shot("2026-11-25-r10-transparency/en_light_ledger.png")]}),
    ("12-calendar", {"kind": "app", "clip": "06-calendar", "skip": 0.3, "badge": "real", "kicker": "Honest predictions",
                     "title": "Ranges,<br>not promises", "chips": ["Confidence shown", "No 'late' counter"]}),
    ("13-end", {"kind": "end"}),
]
