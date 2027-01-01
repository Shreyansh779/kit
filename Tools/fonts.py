"""Makes the app's font files from the variable fonts on Google Fonts. Needs fonttools. Run: python Tools/fonts.py"""
import hashlib
import io
from pathlib import Path
from urllib.parse import quote
from urllib.request import urlopen

from fontTools.subset import Options, Subsetter
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

COMMIT = "d50d12f162efc7bde4ce60f64b03949c56c9f317"
# Each file with git's own fingerprint of it, so a changed download is noticed.
UNBOUNDED = ("unbounded/Unbounded[wght].ttf", "e3c064ddfa3acdd3af2e0f06cd2f2288cc4fcae3")
FIGTREE = ("figtree/Figtree[wght].ttf", "579e2ab5f30beb21cd0b618dd0796b0fce0eff8e")
LICENCES = {"Unbounded": ("unbounded/OFL.txt", "1c7db28325aa3a1e8bd8978ef1d760daf3bb357b"), "Figtree": ("figtree/OFL.txt", "80b12bb3d0c0942676657ef6d125daf4a1e1346d")}
FILES = {"Unbounded-Kit": (UNBOUNDED, 650), "Figtree-Medium": (FIGTREE, 500), "Figtree-SemiBold": (FIGTREE, 600), "Figtree-Bold": (FIGTREE, 700), "Figtree-ExtraBold": (FIGTREE, 800)}
# Latin letters, quotes, dashes, the ellipsis and the rupee sign. The phone draws anything else in its own font.
LETTERS = [*range(0x20, 0x7F), *range(0xA0, 0x180), 0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2026, 0x20B9]


def download(path, fingerprint):
    data = urlopen(f"https://raw.githubusercontent.com/google/fonts/{COMMIT}/ofl/{quote(path)}", timeout=60).read()
    found = hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()
    if found != fingerprint:
        raise SystemExit(f"{path} is not the file it should be: {found}")
    return data


def make(data, name, weight):
    font = instantiateVariableFont(TTFont(io.BytesIO(data)), {"wght": weight})
    options = Options()
    options.layout_features = ["*"]
    subsetter = Subsetter(options)
    subsetter.populate(unicodes=LETTERS)
    subsetter.subset(font)
    for record in (16, 17, 21, 22, 25):
        font["name"].removeNames(nameID=record)
    for record, text in {1: name, 2: "Regular", 3: name, 4: name, 6: name}.items():
        font["name"].setName(text, record, 3, 1, 0x409)
    if name == "Unbounded-Kit":
        # Two-line headings sit close together in the design.
        size = font["head"].unitsPerEm
        font["hhea"].ascent, font["hhea"].descent, font["hhea"].lineGap = round(size * 0.84), -round(size * 0.24), 0
    return font


def report(name, font):
    glyphs, letters, size = font["glyf"], font.getBestCmap(), font["head"].unitsPerEm
    top = max(glyphs[letters[ord(c)]].yMax for c in "bdfhklABC") / size
    bottom = min(glyphs[letters[ord(c)]].yMin for c in "gjpqy") / size
    print(f"{name}: rupee sign {'yes' if 0x20B9 in letters else 'NO'}, letters from {bottom:.2f} to {top:.2f}, line {font['hhea'].descent / size:.2f} to {font['hhea'].ascent / size:.2f}")


if __name__ == "__main__":
    folder = Path("App/Resources/Fonts")
    folder.mkdir(parents=True, exist_ok=True)
    sources = {source: download(*source) for source in (UNBOUNDED, FIGTREE)}
    for name, (source, weight) in FILES.items():
        font = make(sources[source], name, weight)
        font.save(folder / f"{name}.ttf")
        report(name, font)
    for name, licence in LICENCES.items():
        (folder / f"{name}-OFL.txt").write_bytes(download(*licence))
