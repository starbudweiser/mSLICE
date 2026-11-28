#!/usr/bin/env python3
"""mSLICE — captures de l'appli pour les PDF (docs/img) : lance l'appli sans fenêtre (`--capture`), pose l'image de la vidéo dans le lecteur
(AVPlayerLayer n'est pas dessiné par cacheDisplay) puis découpe les panneaux. Données de démonstration seulement (docs/demo-src, hors dépôt).

    MSLICE_APP="/chemin/mSLICE DEV.app" SCRATCH=/tmp/x python3 shots.py [groupe …]      groupes : cut find themes people dialogues windows (tous par défaut)
Variables : DEMO (film sans paroles), DIALOGUE (film avec voix de synthèse), MODELS (dossier des modèles visages/voix), FFMPEG.
"""
import os, subprocess, sys, shutil
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
IMG = os.path.join(ROOT, "docs", "img")
APP = os.environ["MSLICE_APP"] + "/Contents/MacOS/mSLICE"
S = os.environ.get("SCRATCH", "/tmp/mslice-shots")
DEMO = os.environ.get("DEMO", os.path.join(ROOT, "docs", "demo-src", "demo.mp4"))
DIALOGUE = os.environ.get("DIALOGUE", os.path.join(ROOT, "docs", "demo-src", "dialogue.mp4"))
MODELS = os.environ.get("MODELS", os.path.join(S, "models"))
FF = os.environ.get("FFMPEG", os.path.expanduser("~/Library/Caches/mSLICE-ffmpeg/out/bin/ffmpeg"))
SIZE = (1176, 784)
os.makedirs(S, exist_ok=True)

# zones (pixels, capture 2x de 1176 × 784 pt)
PANEL = (1704, 108, 2336, 1556)
TIMELINE = (490, 1040, 1690, 1546)
CARD = (1704, 560, 2336, 1180)


def run(name, video, lang, theme, args=(), idx=None, models=None, wait=3, t=14, size=SIZE):
    """Une capture brute (PNG 2x) ; l'index d'analyse est partagé par `idx` (nom), les modèles par `models`."""
    out = os.path.join(S, f"{name}-{lang}-{theme}.png")
    env = dict(os.environ, MSLICE_MODEL_DIR=models or MODELS, MSLICE_INDEX_DIR=os.path.join(S, "idx-" + (idx or name)))
    os.makedirs(env["MSLICE_INDEX_DIR"], exist_ok=True)
    cmd = [APP, "--capture", out, "--open", video, "-files.history", "()", "--theme", theme, "--scale", "2", "--size", f"{size[0]}x{size[1]}", "--time", str(t), "--wait", str(wait), *args, "-AppleLanguages", f"({lang})"]
    r = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=600)
    if not os.path.exists(out): sys.exit(f"échec {name} {lang} {theme} : {r.stdout[-300:]} {r.stderr[-300:]}")
    fill_video(out, video, t)
    return out


def black_rect(im):
    """Rectangle noir pur du lecteur, cherché depuis un point au milieu."""
    px = im.load(); w, h = im.size
    x0, y0 = int(w * 0.30), int(h * 0.30)
    def black(x, y): return px[x, y][:3] == (0, 0, 0)
    if not black(x0, y0): return None
    l = x0
    while l > 0 and black(l - 1, y0): l -= 1
    r = x0
    while r < w - 1 and black(r + 1, y0): r += 1
    u = y0
    while u > 0 and black(x0, u - 1): u -= 1
    d = y0
    while d < h - 1 and black(x0, d + 1): d += 1
    return l, u, r + 1, d + 1


def fill_video(path, video, t):
    im = Image.open(path).convert("RGB")
    rect = black_rect(im)
    if not rect: return
    l, u, r, d = rect
    frame = os.path.join(S, "frame.png")
    subprocess.run([FF, "-v", "error", "-y", "-ss", str(t), "-i", video, "-frames:v", "1", frame], check=True)
    fr = Image.open(frame).convert("RGB")
    W, H = r - l, d - u
    if H * 16 < W * 9 * 1.18: H -= 112                        # lecteur presque en 16/9 : on laisse la place aux étiquettes (nom, durée)
    k = min(W / fr.width, H / fr.height)
    fw, fh = int(fr.width * k), int(fr.height * k)
    im.paste(fr.resize((fw, fh), Image.LANCZOS), (l + (W - fw) // 2, u + (H - fh) // 2))
    im.save(path)


def save(src, name, box=None, quality=88):
    im = Image.open(src).convert("RGB")
    if box: im = im.crop(box)
    im.save(os.path.join(IMG, name + ".jpg"), quality=quality)


def group_cut():
    for l in ("fr", "en"):
        p = run("edit", DEMO, l, "dark", ["--segments", "8-24,41-52,70-96"], idx="demo")
        save(p, f"ui-edit-{l}-dark"); save(p, f"panel-edit-{l}", PANEL); save(p, f"timeline-{l}", TIMELINE)
        save(run("export", DEMO, l, "dark", ["--segments", "8-24,41-52,70-96", "--state", "export"], idx="demo"), f"ui-export-{l}-dark")
        save(run("options", DEMO, l, "dark", ["--segments", "8-24,41-52,70-96", "--state", "options"], idx="demo"), f"ui-options-{l}-dark")
        save(run("shortcuts", DEMO, l, "dark", ["--state", "shortcuts"], idx="demo"), f"ui-shortcuts-{l}-dark")
        save(run("agent", DEMO, l, "dark", ["--state", "agent"], idx="demo"), f"panel-agent-{l}", PANEL)


def group_find():
    for l in ("fr", "en"):
        for st in ("find-before", "find-running"):
            shutil.rmtree(os.path.join(S, "idx-fresh"), ignore_errors=True)
            p = run(st, DEMO, l, "dark", ["--state", st], idx="fresh", wait=1.5 if st == "find-running" else 3)
            save(p, "pcard-" + st.split("-")[1] + f"-{l}", CARD)
        for th in ("dark", "light"):
            sfx = "" if th == "dark" else "-light"
            p = run("find-results", DEMO, l, th, ["--state", "find-results", "--recognize"], idx="demo", wait=25)
            save(p, f"panel-find-results-{l}{sfx}", PANEL)
            if th == "light": save(p, f"ui-find-results-{l}-light")
            p = run("find-choice", DEMO, l, th, ["--state", "find-choice", "--recognize", "--find", "person:0,!sound:music"], idx="demo", wait=25, t=60)
            save(p, f"panel-find-choice-{l}{sfx}", PANEL)
            if th == "light": save(p, f"ui-find-choice-{l}-light")
        save(run("find-added", DEMO, l, "dark", ["--state", "find-added", "--recognize", "--find", "person:0,!sound:music"], idx="demo", wait=25, t=60), f"panel-find-added-{l}", PANEL)


def group_people():
    for l in ("fr", "en"):
        for th in ("dark", "light"):
            sfx = "dark" if th == "dark" else "light"
            shutil.rmtree(os.path.join(S, "idx-nomodel"), ignore_errors=True)
            save(run("people-models", DIALOGUE, l, th, ["--state", "find-results"], idx="nomodel", models=os.path.join(S, "no-models"), wait=25), f"panel-people-models-{l}-{sfx}", PANEL)
            p = run("people-list", DIALOGUE, l, th, ["--state", "find-results", "--recognize", "--voices"], idx="dlg", wait=14)
            save(p, f"panel-people-list-{l}-{sfx}", PANEL)
            if th == "dark": save(p, f"ui-people-{l}-dark")
            save(run("people-moments", DIALOGUE, l, th, ["--state", "find-results", "--recognize", "--voices", "--proto", "p0", "--mode", "speaks"], idx="dlg", wait=14), f"panel-people-moments-{l}-{sfx}", PANEL)


def group_dialogues():
    for l in ("fr", "en"):
        for th in ("dark", "light"):
            p = run("dialogues", DIALOGUE, l, th, ["--state", "dialogues", "--recognize", "--voices", "--lang", "en-US"], idx="dlg", wait=25)
            save(p, f"panel-dialogues-who-{l}-{th}", PANEL)
            if th == "dark": save(p, f"ui-dialogues-{l}-dark")


def group_themes():
    """Carte « Chercher par thème » ouverte (le pli est un @State : la version d'essai lit `capture.themes` dans les réglages)."""
    for l in ("fr", "en"):
        for th in ("dark", "light"):
            sfx = "" if th == "dark" else "-light"
            p = run("find-themes", DEMO, l, th, ["--state", "find-results", "--recognize", "-capture.themes", "1"], idx="demo", wait=15, size=(1176, 1500))
            save(p, f"panel-find-themes-{l}{sfx}", (1704, 1300, 2336, 2560))


def group_more():
    for l in ("fr", "en"):
        p = run("cut-trim", DIALOGUE, l, "light", ["--segments", "0-30,35-70", "--trim", "0.6"], idx="dlg", wait=10)
        save(p, f"panel-cut-trim-{l}-light", PANEL); save(p, f"ui-cut-trim-{l}-light")
        shutil.rmtree(os.path.join(S, "idx-fresh2"), ignore_errors=True)
        p = run("dialogues-extract", DIALOGUE, l, "light", ["-rightTab", "3"], idx="fresh2", wait=6)
        save(p, f"panel-dialogues-extract-{l}-light", PANEL)


GROUPS = {"more": group_more, "themes": group_themes, "cut": group_cut, "find": group_find, "people": group_people, "dialogues": group_dialogues}
if __name__ == "__main__":
    for g in (sys.argv[1:] or GROUPS): GROUPS[g]()
