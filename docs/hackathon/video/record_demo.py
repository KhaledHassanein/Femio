"""Record the real Femio app on the Android emulator for the demo video, one clip per scene.

Why: judges must see the real app working. This drives a FRESH install (synthetic data only, `pm clear`)
through the flows with adb taps found by on-screen text, and records each flow with `screenrecord`.
Output: recordings/<scene>.mp4 (1080x2400). Needs the emulator running with com.femioapp.femio installed.
Run: python -I record_demo.py            (all scenes, in order: later scenes need the onboarding state)
"""
import os
import pathlib
import re
import subprocess
import time
import xml.etree.ElementTree as ET  # parses uiautomator output from our own emulator (trusted)

ADB = os.path.expandvars(r"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe")
DEV = ["-s", os.environ.get("DEV", "emulator-5554")]
PKG = "com.femioapp.femio"
OUT = pathlib.Path(__file__).resolve().parent / "recordings"


def adb(*a: str) -> subprocess.CompletedProcess:
    return subprocess.run([ADB, *DEV, *a], capture_output=True)


def nodes() -> list:
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    xml = adb("exec-out", "cat", "/sdcard/ui.xml").stdout.decode("utf-8", "replace")
    out = []
    for n in ET.fromstring(xml).iter("node"):
        label = f'{n.get("text") or ""} | {n.get("content-desc") or ""}'
        out.append((" ".join(label.split()), list(map(int, re.findall(r"\d+", n.get("bounds"))))))
    return out


def tap(text: str, nth: int = 0, wait: float = 1.2) -> None:
    """Tap the nth node whose label contains `text` (case-insensitive). Raises if absent."""
    for _ in range(4):  # the screen may still be animating; retry briefly
        hits = [b for l, b in nodes() if text.lower() in l.lower()]
        if len(hits) > nth:
            break
        time.sleep(1.0)
    else:
        raise RuntimeError(f"no node {text!r}")
    b = hits[nth]
    adb("shell", "input", "tap", str((b[0] + b[2]) // 2), str((b[1] + b[3]) // 2))
    time.sleep(wait)


def type_slow(text: str) -> None:
    """Type word by word so the recording shows natural typing."""
    words = text.split(" ")
    for i, w in enumerate(words):
        adb("shell", "input", "text", (w + (" " if i < len(words) - 1 else "")).replace(" ", "%s"))
        time.sleep(0.25)


def swipe(up: bool = True, ms: int = 700) -> None:
    y1, y2 = (1800, 900) if up else (900, 1800)
    adb("shell", "input", "swipe", "540", str(y1), "540", str(y2), str(ms))
    time.sleep(0.8)


def key(code: int) -> None:
    adb("shell", "input", "keyevent", str(code))
    time.sleep(0.6)


class Rec:
    """Context manager: screenrecord on the device, pulled to recordings/<name>.mp4 on exit."""

    def __init__(self, name: str):
        self.name, self.remote = name, f"/sdcard/{name}.mp4"

    def __enter__(self):
        self.p = subprocess.Popen([ADB, *DEV, "shell", "screenrecord", "--bit-rate", "12000000", self.remote])
        time.sleep(1.0)
        return self

    def __exit__(self, *exc):
        time.sleep(0.8)
        adb("shell", "pkill", "-INT", "screenrecord")
        self.p.wait(timeout=20)
        time.sleep(1.5)
        OUT.mkdir(exist_ok=True)
        adb("pull", self.remote, str(OUT / f"{self.name}.mp4"))
        print("recorded", self.name)


def home() -> None:
    """Return to the Today tab with no keyboard or sheet open, by relaunching the activity."""
    key(111)
    adb("shell", "am", "start", "-S", "-n", f"{PKG}/.MainActivity")
    time.sleep(3.5)


def main(start: str = "01") -> None:
    if start == "03":
        adb("shell", "settings", "put", "system", "show_touches", "1")
        home()
        return record_ask()
    if start != "01":  # resume: skip scenes already recorded (app keeps its state)
        return resume(start)
    adb("shell", "pm", "clear", PKG)
    adb("shell", "settings", "put", "system", "show_touches", "1")  # visible taps read better on video
    adb("shell", "am", "start", "-n", f"{PKG}/.MainActivity")
    time.sleep(4)

    with Rec("01-onboarding"):
        time.sleep(1.2)
        tap("Get started")
        tap("Get pregnant")
        tap("Continue")                       # year of birth (default)
        tap("November 9, 2026", wait=0.6)     # last period start
        tap("Continue")
        tap("Continue")                       # period length (default)
        tap("Continue")                       # cycle length (default)
        tap("Under 6 months", wait=1.6)
        time.sleep(1.5)                       # read the assistant intro
        tap("Continue on this phone", wait=2.0)
        tap("Got it", wait=1.0)
        swipe(True)
        time.sleep(1.0)
        swipe(False)

    with Rec("02-log"):
        tap("Tell femio anything", wait=1.0)
        type_slow("positive ovulation test, mild cramps and bloating")
        tap("Turn into log entries", wait=2.5)
        key(4)                                # hide keyboard
        tap("Save 3", wait=2.0)

    record_ask()
    resume("04")


def record_ask() -> None:
    """Ask femio a covered question and show the word-for-word cited answer."""
    with Rec("03-ask"):
        tap("Learn Tab", wait=2.0)
        tap("Ask femio", wait=1.2)
        adb("shell", "input", "tap", "540", "560")
        time.sleep(0.8)
        type_slow("what is the fertile window")
        key(4)
        hits = [b for l, b in nodes() if l.strip() == "| Ask"]  # the button, not the "Ask femio" title
        b = hits[0]
        adb("shell", "input", "tap", str((b[0] + b[2]) // 2), str((b[1] + b[3]) // 2))
        time.sleep(1.0)
        for _ in range(30):                   # wait for the cited answer
            if any("Word for word" in l for l, _ in nodes()):
                break
            time.sleep(1)
        time.sleep(2.5)
        swipe(True, 1200)
        time.sleep(1.5)


def resume(start: str) -> None:
    """Record scenes 04-06 from any state (each starts from a fresh Today screen)."""
    adb("shell", "settings", "put", "system", "show_touches", "1")
    home()
    with Rec("04-safety"):
        tap("Tell femio anything", wait=1.0)
        type_slow("heavy bleeding and feeling dizzy")
        tap("Turn into log entries", wait=1.5)
        key(111)                              # hide keyboard (Escape) to show the whole card
        time.sleep(3.5)

    home()
    with Rec("05-assistant"):
        tap("On this phone", wait=2.0)
        time.sleep(1.5)
        tap("What the AI can see", wait=2.0)
        swipe(True, 900)
        time.sleep(1.5)

    home()
    with Rec("06-calendar"):
        tap("Calendar Tab", wait=2.5)
        swipe(True, 900)
        time.sleep(1.5)

    adb("shell", "settings", "put", "system", "show_touches", "0")


if __name__ == "__main__":
    import sys
    main(sys.argv[1] if len(sys.argv) > 1 else "01")
