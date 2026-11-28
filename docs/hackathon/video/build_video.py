"""Build the #BuildHybridAI demo video (1920x1080): real app recordings + Ava voiceover + captions.

v2 (~1:35, femio-demo.mp4) and v3 (~2:35, femio-demo-v3.mp4: hybrid AI in the first 30 s, then the build-8
features). Scene lists live in video_scenes.py so this file stays the engine.

Why: the owner wanted no dead air, more energy, and the real app. Every scene is exactly as long as its
voiceover plus a short breath; the matching screen recording is time-fitted (sped up or held) into a phone
frame that slides in, beside a headline card. Cards are HTML rendered by headless Chrome; ffmpeg composes.

Inputs : ../voiceover/en-US-AvaNeural[-v3]/<scene>.mp3 (+ texts from ../voiceover/make_voiceover.py),
         recordings/<clip>.mp4 from record_demo.py (real app on the emulator, synthetic data),
         and for v3 stills: app screens rendered from the build-8 code (testing-results/, synthetic data).
Output : femio-demo.mp4 / femio-demo-v3.mp4 next to this file; intermediates in build/ or build-v3/.
Needs  : Chrome and ffmpeg (winget Gyan.FFmpeg). Raises with ffmpeg's stderr on failure.
Run    : python -I build_video.py [v2|v3]
"""
import importlib.util
import pathlib
import re
import subprocess
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import video_scenes  # noqa: E402  (scene lists live beside this engine)

HERE = pathlib.Path(__file__).resolve().parent
VO_DIR = HERE.parent / "voiceover" / "en-US-AvaNeural"
REC = HERE / "recordings"
BUILD = HERE / "build"
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
FF_BIN = next(pathlib.Path.home().glob(r"AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg*/*/bin"))
FFMPEG, FFPROBE = str(FF_BIN / "ffmpeg.exe"), str(FF_BIN / "ffprobe.exe")
FPS, LEAD, TAIL = 30, 0.25, 0.55

# Phone geometry (screen area inside the bezel) — shared by the HTML card and the ffmpeg overlay.
SX, SY, SW, SH, RADIUS = 1300, 92, 405, 900, 46

CSS = """
:root{--p950:#260A1F;--p900:#3F1534;--p700:#6B2558;--p200:#EBC6DE;--p100:#F5E3EF;--rose:#EE6A8C;--peach:#F7B394;--saff:#E5BC6B;--porc:#FBF7F3;--sage:#7FBFAD}
*{box-sizing:border-box;margin:0}
body{width:1920px;height:1080px;overflow:hidden;font-family:'Plus Jakarta Sans',sans-serif;color:var(--porc);position:relative;
 background:radial-gradient(110% 95% at 78% 18%,#8A3572 0%,var(--p700) 32%,var(--p900) 68%,var(--p950) 100%)}
.serif{font-family:'Newsreader',serif}
.grad{background:linear-gradient(90deg,var(--rose),var(--peach),var(--saff));-webkit-background-clip:text;color:transparent}
.logo{position:absolute;left:110px;top:70px;display:flex;align-items:center;gap:14px;font-family:'Newsreader',serif;font-size:46px;font-weight:600}
.kicker{font-size:24px;font-weight:800;letter-spacing:3px;text-transform:uppercase;color:var(--saff)}
.chip{display:inline-block;font-size:24px;font-weight:700;padding:12px 22px;border-radius:999px;margin:0 12px 14px 0;
 background:rgba(251,247,243,.1);border:1.5px solid rgba(251,247,243,.3)}
.chip.hot{background:linear-gradient(90deg,var(--rose),var(--peach));color:var(--p950);border:none}
.bezel{position:absolute;border:14px solid var(--p950);border-radius:60px;background:#000;box-shadow:0 40px 90px rgba(0,0,0,.55)}
.glow{position:absolute;width:900px;height:900px;border-radius:50%;background:radial-gradient(circle,rgba(247,179,148,.22),transparent 65%)}
.badge{position:absolute;left:110px;top:160px;font-size:21px;font-weight:700;padding:9px 18px;border-radius:999px;
 background:rgba(38,10,31,.55);border:1.5px solid rgba(251,247,243,.28);color:var(--p100)}
.badge i{display:inline-block;width:11px;height:11px;border-radius:50%;margin-right:10px;vertical-align:1px;background:var(--sage)}
.badge.demo i{background:var(--saff)}
.lane{border-radius:30px;padding:30px 32px;background:rgba(251,247,243,.08);border:2px solid rgba(251,247,243,.2)}
.lane h3{font-size:40px;font-weight:800;margin:10px 0 8px}
.lane code{font-family:Consolas,monospace;font-size:22px;color:var(--sage)}
.lane ul{margin:18px 0 0;padding-left:26px;font-size:26px;line-height:1.6;color:var(--p100)}
"""
FONTS = ('<link href="https://fonts.googleapis.com/css2?family=Newsreader:opsz,wght@6..72,500;6..72,600'
         '&family=Plus+Jakarta+Sans:wght@500;600;700;800&display=swap" rel="stylesheet">')
LOGO = ('<svg width="{s}" height="{s}" viewBox="-256 -256 512 512"><defs><linearGradient id="pt" x1="0" y1="20" x2="0" '
        'y2="-212" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#EE6A8C"/><stop offset=".55" '
        'stop-color="#F7B394"/><stop offset="1" stop-color="#E5BC6B"/></linearGradient></defs><g fill="url(#pt)">'
        '<path id="pe" d="M0,20 C40,-48 40,-144 0,-212 C-40,-144 -40,-48 0,20 Z"/>'
        + "".join(f'<use href="#pe" transform="rotate({a})"/>' for a in (60, 120, 180, 240, 300))
        + '<circle r="40" fill="#FFF8F1"/><circle r="22" fill="#6B2558"/></g></svg>')


BADGES = {
    "real": '<div class="badge"><i></i>Real app recording · emulator · synthetic data</div>',
    "demo": '<div class="badge demo"><i></i>Demo, scripted · screens rendered from the build-8 code · synthetic data</div>',
}

# v3 scene 2: the hybrid split, shown before any feature so judges see the architecture first.
DIAGRAM = (
    '<div class="glow" style="left:1000px;top:-160px"></div>'
    f'<div class="logo">{LOGO.format(s=50)}femio</div>'
    '<div style="position:absolute;left:110px;top:170px"><div class="kicker">Firebase AI Logic · hybrid inference</div>'
    '<div class="serif" style="font-size:80px;line-height:1.05;margin-top:12px">Her record never leaves '
    '<span class="grad">her phone</span></div></div>'
    '<div style="position:absolute;left:110px;right:110px;top:400px;display:grid;'
    'grid-template-columns:0.8fr 1.25fr 1.25fr;gap:30px">'
    '<div class="lane" style="border-color:rgba(229,188,107,.6)"><div class="kicker">First, always</div>'
    '<h3>Safety rules</h3><ul><li>Red flags open urgent help</li><li>Contraception advice refused</li>'
    '<li>Run before any model</li></ul></div>'
    '<div class="lane" style="background:rgba(127,191,173,.16);border-color:rgba(127,191,173,.6)">'
    '<div class="kicker">On her phone</div><h3>Gemini Nano</h3><code>InferenceMode.ONLY_ON_DEVICE</code>'
    '<ul><li>Say it → log entries</li><li>Read a lab report, photo or PDF</li><li>Ask femio · After a visit</li></ul></div>'
    '<div class="lane" style="border-style:dashed"><div class="kicker">Only if she opts in</div>'
    '<h3>Cloud boost</h3><code>PREFER_ON_DEVICE · App Check</code>'
    '<ul><li>A question she approved</li><li>Four broad facts</li><li>One record she previewed</li></ul></div></div>')


def card(spec: dict) -> str:
    """Return body HTML for a scene card. App cards leave the phone screen black (video goes there) and
    keep the bottom-left band clear for captions."""
    k = spec["kind"]
    if k == "hook":
        return ('<div class="glow" style="left:900px;top:-100px"></div>'
                '<div style="position:absolute;left:160px;top:190px">'
                '<div class="serif" style="font-size:180px;font-weight:500;line-height:1">2:00 <span class="grad">AM</span></div>'
                '<div style="font-size:46px;line-height:1.55;margin-top:44px;color:var(--p100)">A question about her body.<br>'
                'Ads. Guesses. No sources.<br>Apps that want her private data.</div>'
                '<div class="serif grad" style="font-size:64px;margin-top:40px">She deserves better.</div></div>')
    if k == "end":
        return ('<div class="glow" style="left:510px;top:40px"></div>'
                '<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;padding-bottom:150px">'
                f'{LOGO.format(s=140)}<div class="serif" style="font-size:150px;font-weight:600;line-height:1.05">femio</div>'
                '<div class="serif" style="font-size:56px;margin-top:4px">AI Assisted Female <span class="grad">Health &amp; Wellness</span></div>'
                '<div style="margin-top:44px">' + "".join(f'<span class="chip">{c}</span>' for c in
                ["Private by design", "Trusted sources", "Firebase AI Logic", "Gemini Nano", "Android"]) + '</div>'
                '<div style="font-size:28px;margin-top:16px;color:var(--p200)">femioapp.com</div></div>')
    if k == "diagram":
        return DIAGRAM
    extra = ""
    if spec.get("flow"):
        step = ('<div style="display:flex;align-items:center;gap:14px;margin-bottom:16px"><span class="chip {c}" '
                'style="margin:0">{a}</span><span style="font-size:22px;color:var(--p100)">{b}</span></div>')
        extra = (step.format(c="hot", a="On-device", b="Gemini Nano, ONLY_ON_DEVICE")
                 + step.format(c="", a="Cloud boost", b="off by default · opt-in · PREFER_ON_DEVICE")
                 + step.format(c="", a="App Check", b="every call protected"))
    else:
        extra = "".join(f'<span class="chip{" hot" if i == 0 else ""}">{c}</span>' for i, c in enumerate(spec["chips"]))
    badge = BADGES.get(spec.get("badge", ""), "")
    return (f'<div class="glow" style="left:1050px;top:80px"></div><div class="logo">{LOGO.format(s=50)}femio</div>{badge}'
            f'<div style="position:absolute;left:110px;top:250px;width:1050px"><div class="kicker">{spec["kicker"]}</div>'
            f'<div class="serif" style="font-size:104px;line-height:1.02;margin:18px 0 34px">{spec["title"]}</div>'
            f'<div style="width:1000px">{extra}</div></div>'
            f'<div class="bezel" style="left:{SX - 14}px;top:{SY - 14}px;width:{SW + 28}px;height:{SH + 28}px"></div>')


def run(*args: str, cwd=None) -> str:
    r = subprocess.run(args, capture_output=True, text=True, cwd=cwd)
    if r.returncode:
        raise RuntimeError(f"{args[0]} failed:\n{r.stderr[-2500:]}")
    return r.stdout


def duration(path: pathlib.Path) -> float:
    return float(run(FFPROBE, "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)))


def srt_time(t: float) -> str:
    ms = int(round(t * 1000))
    return f"{ms // 3600000:02}:{ms // 60000 % 60:02}:{ms // 1000 % 60:02},{ms % 1000:03}"


def load_texts(version: str = "v2") -> dict:
    """Scene id -> narration, from the voiceover script (so captions always match the audio)."""
    spec = importlib.util.spec_from_file_location("vo", HERE.parent / "voiceover" / "make_voiceover.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return dict(mod.SCENES_V3 if version == "v3" else mod.SCENES)


def make_mask() -> pathlib.Path:
    """White rounded rectangle on black, the shape of the phone screen (alpha for the recording)."""
    m = BUILD / "mask.png"
    im = Image.new("L", (SW, SH), 0)
    ImageDraw.Draw(im).rounded_rectangle((0, 0, SW - 1, SH - 1), RADIUS, fill=255)
    im.save(m)
    return m


def stills_clip(paths: list, length: float, out: pathlib.Path) -> pathlib.Path:
    """Slideshow of app screens (equal time each, 0.35 s cross-fades), cropped to the phone screen shape."""
    n, x = len(paths), 0.35
    seg = length / n
    inputs, chains = [], []
    for i, p in enumerate(paths):
        inputs += ["-loop", "1", "-t", f"{seg + (x if i < n - 1 else 0):.3f}", "-i", str(p)]
        chains.append(f"[{i}:v]scale=-2:{SH},crop={SW}:{SH},setsar=1,fps={FPS},format=yuv420p[s{i}]")
    last = "s0"
    for i in range(1, n):
        chains.append(f"[{last}][s{i}]xfade=transition=fade:duration={x}:offset={i * seg:.3f}[x{i}]")
        last = f"x{i}"
    run(FFMPEG, "-y", *inputs, "-filter_complex", ";".join(chains), "-map", f"[{last}]",
        "-c:v", "libx264", "-crf", "16", "-pix_fmt", "yuv420p", str(out))
    return out


def main(version: str = "v2") -> None:
    """Build one version end to end. Raises RuntimeError with ffmpeg/Chrome stderr on failure."""
    global BUILD
    scenes = video_scenes.V3 if version == "v3" else video_scenes.V2
    vo_dir = VO_DIR.with_name(VO_DIR.name + ("-v3" if version == "v3" else ""))
    BUILD = HERE / ("build-v3" if version == "v3" else "build")
    BUILD.mkdir(exist_ok=True)
    mask, texts, clips, cues, t0 = make_mask(), load_texts(version), [], [], 0.0
    for sid, spec in scenes:
        audio = vo_dir / f"{sid}.mp3"
        voice = duration(audio)
        length = LEAD + voice + TAIL
        html, png, out = BUILD / f"{sid}.html", BUILD / f"{sid}.png", BUILD / f"{sid}.mp4"
        html.write_text(f"<!doctype html><html><head><meta charset='utf-8'>{FONTS}<style>{CSS}</style></head>"
                        f"<body>{card(spec)}</body></html>", encoding="utf-8")
        run(CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--virtual-time-budget=6000",
            "--window-size=1920,1080", f"--screenshot={png}", html.as_uri())
        fade = f"fade=t=in:st=0:d=0.3,fade=t=out:st={length - 0.3:.2f}:d=0.3"
        aud = f"[1:a]adelay={int(LEAD * 1000)}:all=1,apad[a]"
        rec = None
        if "stills" in spec:
            spec = {**spec, "skip": 0.0}
            rec = stills_clip(spec["stills"], length + 0.6, BUILD / f"{sid}-stills.mp4")
        elif "clip" in spec:
            rec = REC / f"{spec['clip']}.mp4"
        if rec:
            usable = duration(rec) - spec["skip"] - 0.6
            speed = max(usable / length, 1.0)  # faster when the take is long; hold the last frame when short
            slide = f"{SY}+max(0\\,(0.45-t)/0.45)*260"
            fc = (f"[2:v]trim=start={spec['skip']},setpts=(PTS-STARTPTS)/{speed:.4f},fps={FPS},"
                  f"tpad=stop_mode=clone:stop_duration={length},scale={SW}:{SH},format=rgba[r];"
                  f"[3:v]format=gray,scale={SW}:{SH}[m];[r][m]alphamerge[ph];"
                  f"[0:v][ph]overlay=x={SX}:y='{slide}':shortest=0,{fade},format=yuv420p[v];{aud}")
            inputs = ["-loop", "1", "-i", str(png), "-i", str(audio), "-i", str(rec), "-loop", "1", "-i", str(mask)]
        else:
            frames = int(length * FPS)
            fc = (f"[0:v]scale=3840:2160,zoompan=z='1+0.05*on/{frames}':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)'"
                  f":d=1:s=1920x1080:fps={FPS},{fade},format=yuv420p[v];{aud}")
            inputs = ["-loop", "1", "-i", str(png), "-i", str(audio)]
        run(FFMPEG, "-y", *inputs, "-t", f"{length:.3f}", "-filter_complex", fc, "-map", "[v]", "-map", "[a]",
            "-r", str(FPS), "-c:v", "libx264", "-preset", "medium", "-crf", "18",
            "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-ac", "2", str(out))
        clips.append(out)
        sentences = [s for s in re.split(r"(?<=[.!?:])\s+", texts[sid]) if s]
        total, t = sum(len(s) for s in sentences), t0 + LEAD
        for s in sentences:
            dt = voice * len(s) / total
            cues.append((t, t + dt, s))
            t += dt
        t0 += length
    (BUILD / "list.txt").write_text("".join(f"file '{c.as_posix()}'\n" for c in clips), encoding="utf-8")
    (BUILD / "captions.srt").write_text(
        "".join(f"{i}\n{srt_time(a)} --> {srt_time(b)}\n{s}\n\n" for i, (a, b, s) in enumerate(cues, 1)), encoding="utf-8")
    run(FFMPEG, "-y", "-f", "concat", "-safe", "0", "-i", "list.txt", "-c", "copy", "joined.mp4", cwd=BUILD)
    # Captions bottom-left, clear of the phone. libass sizes SRT styles on a 384x288 play area,
    # so these numbers are 1/5 (x) and 1/3.75 (y) of the 1920x1080 pixels they stand for.
    style = ("FontName=Segoe UI,FontSize=9,Bold=1,PrimaryColour=&H00F3F7FB,BackColour=&H60260A1F,BorderStyle=4,"
             "Outline=0,Shadow=0,Alignment=1,MarginL=22,MarginR=150,MarginV=18")
    out = HERE / ("femio-demo-v3.mp4" if version == "v3" else "femio-demo.mp4")
    run(FFMPEG, "-y", "-i", "joined.mp4", "-vf",
        f"subtitles=captions.srt:force_style='{style}'",
        "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-c:a", "copy", str(out), cwd=BUILD)
    print(f"{out}  {duration(out):.1f}s")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "v2")
