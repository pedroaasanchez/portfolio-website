"""Fill the web/ placeholders in a Flutter build and render its link-preview image.

Usage: DISPLAY_NAME=... SITE_URL=https://example.com SITE_DESCRIPTION=... \
       python3 tool/personalize_web.py build/web

Keeps personal details out of the committed files: CI passes them from secrets.
The preview image uses assets/images/portrait.jpg and needs Chrome/Chromium
(set CHROME to its path if it isn't google-chrome on PATH).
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

ROOT = pathlib.Path(__file__).resolve().parent.parent


def env(name):
    value = os.environ.get(name, "").strip()
    if not value:
        sys.exit(f"{name} is not set")
    return value


def main(out):
    name = env("DISPLAY_NAME")
    url = env("SITE_URL").rstrip("/")
    if urlparse(url).scheme != "https":
        sys.exit("SITE_URL must start with https://")
    values = {
        "__DISPLAY_NAME__": name,
        "__SITE_URL__": url,
        "__SITE_DESCRIPTION__": env("SITE_DESCRIPTION"),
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

    template = (ROOT / "tool/og-image.html").read_text(encoding="utf-8")
    template = template.replace("__PORTRAIT__", (ROOT / "assets/images/portrait.jpg").as_uri())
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


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]))
