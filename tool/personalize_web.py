"""Fill the web/ placeholders in a Flutter build and make its images from the portrait.

Usage: python3 tool/personalize_web.py build/web

Keeps personal details out of the committed files: name, URL and description
come from content/content.yaml (site:), and assets/images/portrait.jpg (copied
from content/portrait.jpg) makes the favicon, PWA icons and link-preview image.
Both are gitignored. Needs Pillow, PyYAML, and Chrome/Chromium for the preview
(set CHROME if it isn't google-chrome on PATH).
"""
import html
import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile
from urllib.parse import urlparse

import yaml
from PIL import Image, ImageOps

ROOT = pathlib.Path(__file__).resolve().parent.parent
PORTRAIT = ROOT / "assets/images/portrait.jpg"
CONTENT = ROOT / "content/content.yaml"
ACCENT = "#D97706"  # SiteConfig.accentColor, used as the maskable icons' padding


def site(key):
    value = str((yaml.safe_load(CONTENT.read_text(encoding="utf-8"))["site"] or {}).get(key) or "").strip()
    if not value:
        sys.exit(f"site.{key} is empty in {CONTENT}")
    return value


def main(out):
    if not PORTRAIT.is_file():
        sys.exit(f"{PORTRAIT} is missing")
    name = site("name")
    url = site("url").rstrip("/")
    if urlparse(url).scheme != "https":
        sys.exit("site.url must start with https://")
    values = {
        "__DISPLAY_NAME__": name,
        "__SITE_URL__": url,
        "__SITE_DESCRIPTION__": site("description"),
    }

    def fill(text, escape):
        for key, value in values.items():
            text = text.replace(key, escape(value))
        return text

    for file, escape in [
        ("index.html", html.escape),
        ("robots.txt", str),
        ("sitemap.xml", html.escape),
        ("manifest.json", lambda v: json.dumps(v)[1:-1]),
    ]:
        path = out / file
        path.write_text(fill(path.read_text(encoding="utf-8"), escape), encoding="utf-8")

    write_icons(out)
    template = (ROOT / "tool/og-image.html").read_text(encoding="utf-8")
    template = template.replace("__PORTRAIT__", PORTRAIT.as_uri())
    template = template.replace("__SITE_HOST__", html.escape(urlparse(url).hostname))
    template = template.replace("__DISPLAY_NAME__", html.escape(name))
    chrome = os.environ.get("CHROME") or shutil.which("google-chrome") or sys.exit("Chrome not found; set CHROME")
    with tempfile.TemporaryDirectory() as tmp:
        page = pathlib.Path(tmp, "og.html")
        page.write_text(template, encoding="utf-8")
        subprocess.run([
            chrome, "--headless", "--no-sandbox", "--disable-gpu", "--hide-scrollbars",
            "--window-size=1200,630", "--virtual-time-budget=10000",
            f"--screenshot={(out / 'og-image.png').resolve()}", page.as_uri(),
        ], check=True, capture_output=True)


def write_icons(out):
    # Square crop biased to the top, where the face usually is.
    square = ImageOps.fit(Image.open(PORTRAIT).convert("RGB"), (512, 512), Image.LANCZOS, centering=(0.5, 0.2))
    (out / "icons").mkdir(exist_ok=True)
    square.resize((32, 32), Image.LANCZOS).save(out / "favicon.png")
    for size in (192, 512):
        square.resize((size, size), Image.LANCZOS).save(out / f"icons/Icon-{size}.png")
        # Maskable icons keep the image inside the central 80% safe zone.
        inner = round(size * 0.8)
        maskable = Image.new("RGB", (size, size), ACCENT)
        maskable.paste(square.resize((inner, inner), Image.LANCZOS), ((size - inner) // 2,) * 2)
        maskable.save(out / f"icons/Icon-maskable-{size}.png")


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]))
