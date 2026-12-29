"""Make the Workshop images (needs Pillow).

    python tools/make-workshop-images.py --templates <Templates folder>

The captures in docs/images/workshop/source come from the DevTests batch `page-shots`.
"""
import argparse
import importlib.util
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance

ROOT = Path(__file__).resolve().parent.parent
IMAGES = ROOT / "docs/images/workshop"
SOURCE = IMAGES / "source"
ACCENT = (240, 164, 74)  # Transmog's own orange, a little brighter


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--templates", required=True, type=Path)
    parser.add_argument("--title-font", default="C:/Windows/Fonts/impact.ttf")
    args = parser.parse_args()
    spec = importlib.util.spec_from_file_location("thumbnail", args.templates / "Steam/workshop-thumbnail.py")
    lockup = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(lockup)
    font = args.title_font

    def piece(name, crop, size):
        """Part of a capture, brightened because the game's windows are dark."""
        return ImageEnhance.Brightness(lockup.cover(SOURCE / name, crop, size).convert("RGB")).enhance(1.4).convert("RGBA")

    # The new character in a kept look, beside the looks that came back.
    preview = Image.new("RGBA", (1024, 1024), lockup.INK)
    preview.alpha_composite(piece("window-picked.png", (296, 150, 140, 249), (440, 784)), (0, 0))
    preview.alpha_composite(piece("window-picked.png", (815, 200, 162, 217), (584, 784)), (440, 0))
    preview = lockup.bottom_shade(preview, 700, 235)
    lockup.draw_title(preview, "KEEP UNLOCKS", font, ACCENT, 1024 / 720)
    # The game's uploader takes a 256 x 256 preview.
    preview.convert("RGB").resize((256, 256), Image.LANCZOS).save(ROOT / "preview.png", optimize=True)

    # The list of looks after a death, without the mod on the left and with it on the right.
    cover = Image.new("RGBA", (1280, 720), lockup.INK)
    crop = (656, 200, 322, 218)
    cover.alpha_composite(piece("window-without.png", crop, (640, 433)), (0, 122))
    cover.alpha_composite(piece("window-with.png", crop, (640, 433)), (640, 122))
    ImageDraw.Draw(cover).rectangle((637, 0, 643, 555), fill=lockup.CREAM)
    lockup.draw_arrow(cover, 500, 340, ACCENT, 1)
    lockup.draw_title(cover, "TRANSMOG KEEP UNLOCKS", font, ACCENT, 1)
    lockup.draw_label(cover, "DIE WITHOUT IT", 320, font, lockup.CREAM, 1)
    lockup.draw_label(cover, "DIE WITH IT", 940, font, ACCENT, 1)
    lockup.draw_version(cover, "B42", font, 1)
    cover = cover.convert("RGB")
    cover.save(IMAGES / "cover.png", optimize=True)
    (ROOT / "artifacts").mkdir(exist_ok=True)
    cover.resize(lockup.TILE, Image.LANCZOS).save(ROOT / "artifacts/preview-tile.png")

    window = Image.open(SOURCE / "window-picked.png").convert("RGB").crop((178, 100, 1094, 616))
    window.save(IMAGES / "next-character.png", optimize=True)


if __name__ == "__main__":
    main()
