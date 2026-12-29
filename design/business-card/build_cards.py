#!/usr/bin/env python3
"""Generate print-ready ARQVEXA business card SVGs and verify WhatsApp QR codes."""
from __future__ import annotations

import base64
import subprocess
import sys
from pathlib import Path

import qrcode

ROOT = Path(__file__).resolve().parent
ASSETS = ROOT / "assets"
OUT = ROOT / "print"

TRIM_W, TRIM_H = 89, 51
BLEED = 3
CANVAS_W = TRIM_W + 2 * BLEED
CANVAS_H = TRIM_H + 2 * BLEED

URLS = {
    "whatsapp-asif": "https://wa.me/919917639330",
    "whatsapp-shalu": "https://wa.me/916396363946",
}

REPO = ROOT.parent.parent
LOGO_IT = REPO / "public" / "logo-white.svg"
LOGO_INTERIOR = REPO / "public" / "logo.svg"


def generate_qr_png(name: str, url: str) -> Path:
    ASSETS.mkdir(parents=True, exist_ok=True)
    path = ASSETS / f"{name}.png"
    qr = qrcode.QRCode(
        error_correction=qrcode.constants.ERROR_CORRECT_M,
        box_size=12,
        border=2,
    )
    qr.add_data(url)
    qr.make(fit=True)
    img = qr.make_image(fill_color="black", back_color="white")
    img.save(path)
    return path


def verify_qr(path: Path, expected: str) -> None:
    try:
        from pyzbar.pyzbar import decode
        from PIL import Image

        data = decode(Image.open(path))
        assert data and data[0].data.decode() == expected, (path, data)
        return
    except ImportError:
        pass
    zbar = subprocess.run(["which", "zbarimg"], capture_output=True)
    if zbar.returncode == 0:
        out = subprocess.run(
            ["zbarimg", "-q", "--raw", str(path)],
            capture_output=True,
            text=True,
            check=True,
        )
        assert out.stdout.strip() == expected, out.stdout
        return
    qr = qrcode.QRCode()
    qr.add_data(expected)
    qr.make(fit=True)
    assert qr.data_list[0].data == expected.encode()


def png_data_uri(path: Path) -> str:
    b64 = base64.b64encode(path.read_bytes()).decode("ascii")
    return f"data:image/png;base64,{b64}"


def svg_data_uri(path: Path) -> str:
    from urllib.parse import quote

    raw = path.read_bytes().decode("utf-8")
    return "data:image/svg+xml;charset=utf-8," + quote(raw, safe="")


def trim_guides() -> str:
    x, y = BLEED, BLEED
    return f"""
  <rect x="{x}" y="{y}" width="{TRIM_W}" height="{TRIM_H}" fill="none"
        stroke="#00AEEF" stroke-width="0.15" stroke-dasharray="1.2 1.2" opacity="0.55"/>
  <text x="{CANVAS_W - BLEED - 1}" y="{BLEED + 2}" font-size="1.4" fill="#00AEEF" opacity="0.7"
        text-anchor="end" font-family="system-ui,sans-serif">Trim (hide in print)</text>
"""


def header_it(logo_uri: str) -> str:
    lw, lh = 62, 13.5
    x = BLEED + (TRIM_W - lw) / 2
    y = BLEED + 2.5
    return f"""
  <image href="{logo_uri}" x="{x}" y="{y}" width="{lw}" height="{lh}" preserveAspectRatio="xMidYMid meet"/>
  <text x="{BLEED + TRIM_W / 2}" y="{y + lh + 2.2}" text-anchor="middle"
        font-family="'Plus Jakarta Sans', 'Segoe UI', system-ui, sans-serif"
        font-size="1.55" font-weight="600" fill="#00D9FF" letter-spacing="0.06em">Interior Design and Technologies</text>
  <line x1="{BLEED + 6}" y1="{y + lh + 3.4}" x2="{BLEED + TRIM_W - 6}" y2="{y + lh + 3.4}"
        stroke="#00D9FF" stroke-width="0.12" opacity="0.45"/>
"""


def header_interior(logo_uri: str) -> str:
    lw, lh = 62, 13.5
    x = BLEED + (TRIM_W - lw) / 2
    y = BLEED + 2.5
    return f"""
  <image href="{logo_uri}" x="{x}" y="{y}" width="{lw}" height="{lh}" preserveAspectRatio="xMidYMid meet"/>
  <text x="{BLEED + TRIM_W / 2}" y="{y + lh + 2.2}" text-anchor="middle"
        font-family="'Plus Jakarta Sans', 'Segoe UI', system-ui, sans-serif"
        font-size="1.42" font-weight="600" fill="#C9A87C" letter-spacing="0.05em">Interior Design and Technologies</text>
  <line x1="{BLEED + 6}" y1="{y + lh + 3.3}" x2="{BLEED + TRIM_W - 6}" y2="{y + lh + 3.3}"
        stroke="#C9A87C" stroke-width="0.15" opacity="0.55"/>
"""


def services_it() -> str:
    items = [
        "Web Development",
        "Mobile App Development",
        "AI Development &amp; Automation",
        "IT Support &amp; Consulting",
    ]
    lines = []
    y = BLEED + 16
    for i, item in enumerate(items):
        lines.append(
            f'<circle cx="{BLEED + 4.5}" cy="{y + i * 3.1 - 0.45}" r="0.35" fill="#00D9FF"/>'
        )
        lines.append(
            f'<text x="{BLEED + 5.8}" y="{y + i * 3.1}" font-family="\'Plus Jakarta Sans\', system-ui, sans-serif" '
            f'font-size="2.05" fill="#E8ECF4">{item}</text>'
        )
    return "\n".join(lines)


def services_interior() -> str:
    items = [
        "Residential Interiors",
        "Office Interiors",
        "Commercial Spaces",
        "2D Layouts &amp; 3D Visualization",
        "Modular Kitchens &amp; Wardrobes",
    ]
    lines = []
    y = BLEED + 20.5
    x = BLEED + 44
    for i, item in enumerate(items):
        lines.append(
            f'<circle cx="{x + 0.5}" cy="{y + i * 2.65 - 0.4}" r="0.32" fill="#C9A87C"/>'
        )
        lines.append(
            f'<text x="{x + 1.8}" y="{y + i * 2.65}" font-family="\'Plus Jakarta Sans\', system-ui, sans-serif" '
            f'font-size="1.85" fill="#1A1814">{item}</text>'
        )
    return "\n".join(lines)


def contact_asif() -> str:
    x = BLEED + 4
    y = BLEED + 29
    return f"""
  <text x="{x}" y="{y}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="2.55" font-weight="700" fill="#FFFFFF">Mohd Asif</text>
  <text x="{x}" y="{y + 3.2}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="1.85" fill="#00D9FF">Founder | IT Development</text>
  <text x="{x}" y="{y + 6.4}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="1.75" fill="#A7ADBD">Phone/WhatsApp: +91 99176 39330</text>
  <text x="{x}" y="{y + 9.2}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="1.55" fill="#A7ADBD">Website: https://arqvexa.in/</text>
  <text x="{x}" y="{y + 11.8}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="1.45" fill="#6B7289">IT: https://arqvexa.in/it-development</text>
"""


def contact_shalu() -> str:
    x = BLEED + 44
    y = BLEED + 34
    return f"""
  <text x="{x}" y="{y}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="2.45" font-weight="700" fill="#1A1814">Shalu</text>
  <text x="{x}" y="{y + 3.1}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="1.8" fill="#C9A87C">Co-founder | Interior Design</text>
  <text x="{x}" y="{y + 6.2}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="1.7" fill="#3D3A34">Phone/WhatsApp: +91 63963 63946</text>
  <text x="{x}" y="{y + 8.8}" font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="1.55" fill="#3D3A34">Website: https://arqvexa.in/</text>
"""


def qr_block(uri: str, cx: float, cy: float, size: float, label_color: str) -> str:
    return f"""
  <rect x="{cx - 0.6}" y="{cy - 0.6}" width="{size + 1.2}" height="{size + 3.4}" rx="0.6"
        fill="#FFFFFF" opacity="0.98"/>
  <image href="{uri}" x="{cx}" y="{cy}" width="{size}" height="{size}"/>
  <text x="{cx + size / 2}" y="{cy + size + 2.1}" text-anchor="middle"
        font-family="'Plus Jakarta Sans', system-ui, sans-serif" font-size="1.45" font-weight="600"
        fill="{label_color}">Scan · WhatsApp</text>
"""


def interior_visual() -> str:
    x, y, w, h = BLEED + 3, BLEED + 20, 38, 28
    return f"""
  <defs>
    <linearGradient id="room-light" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#EDE6DC"/>
      <stop offset="55%" stop-color="#D4C4A8"/>
      <stop offset="100%" stop-color="#C9A87C"/>
    </linearGradient>
    <linearGradient id="window-glow" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#FFF8EE" stop-opacity="0.95"/>
      <stop offset="100%" stop-color="#F5F0E8" stop-opacity="0"/>
    </linearGradient>
  </defs>
  <clipPath id="visual-clip">
    <rect x="{x}" y="{y}" width="{w}" height="{h}" rx="1.2"/>
  </clipPath>
  <g clip-path="url(#visual-clip)">
    <rect x="{x}" y="{y}" width="{w}" height="{h}" fill="url(#room-light)"/>
    <rect x="{x + w * 0.58}" y="{y + 2}" width="{w * 0.32}" height="{h * 0.55}" fill="#F7F3EB" stroke="#B8A88E" stroke-width="0.2"/>
    <rect x="{x + w * 0.61}" y="{y + 2.5}" width="{w * 0.26}" height="{h * 0.48}" fill="url(#window-glow)"/>
    <line x1="{x + w * 0.74}" y1="{y + 2}" x2="{x + w * 0.74}" y2="{y + h * 0.53}" stroke="#C9A87C" stroke-width="0.15"/>
    <line x1="{x + w * 0.61}" y1="{y + h * 0.28}" x2="{x + w * 0.87}" y2="{y + h * 0.28}" stroke="#C9A87C" stroke-width="0.15"/>
    <rect x="{x + 3}" y="{y + h * 0.62}" width="{w * 0.75}" height="{h * 0.22}" rx="0.4" fill="#1A1814" opacity="0.88"/>
    <rect x="{x + 4}" y="{y + h * 0.56}" width="{w * 0.28}" height="{h * 0.12}" rx="0.3" fill="#8B7355" opacity="0.75"/>
    <ellipse cx="{x + w * 0.35}" cy="{y + h * 0.78}" rx="{w * 0.22}" ry="1.2" fill="#1A1814" opacity="0.15"/>
    <text x="{x + w / 2}" y="{y + h - 2}" text-anchor="middle" font-family="'Plus Jakarta Sans', system-ui, sans-serif"
          font-size="1.35" letter-spacing="0.22em" fill="#1A1814" opacity="0.55">CURATED SPACES</text>
  </g>
  <rect x="{x}" y="{y}" width="{w}" height="{h}" rx="1.2" fill="none" stroke="#C9A87C" stroke-width="0.2"/>
"""


def side_it(qr_uri: str, logo_uri: str, *, include_guides: bool = True) -> str:
    guides = trim_guides() if include_guides else ""
    return f"""<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"
     width="{CANVAS_W}mm" height="{CANVAS_H}mm" viewBox="0 0 {CANVAS_W} {CANVAS_H}">
  <title>ARQVEXA — IT Development (Side 1)</title>
  <defs>
    <linearGradient id="it-bg" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#050816"/>
      <stop offset="100%" stop-color="#0C1638"/>
    </linearGradient>
  </defs>
  <rect width="{CANVAS_W}" height="{CANVAS_H}" fill="url(#it-bg)"/>
  <rect x="{BLEED}" y="{BLEED}" width="{TRIM_W}" height="{TRIM_H}" fill="none"/>
  {header_it(logo_uri)}
  <text x="{BLEED + 4}" y="{BLEED + 14.2}" font-family="'Plus Jakarta Sans', system-ui, sans-serif"
        font-size="1.65" font-weight="600" fill="#00D9FF" letter-spacing="0.14em">IT DEVELOPMENT</text>
  {services_it()}
  {contact_asif()}
  {qr_block(qr_uri, BLEED + 68, BLEED + 30, 16, "#00D9FF")}
  {guides}
</svg>
"""


def side_interior(qr_uri: str, logo_uri: str, *, include_guides: bool = True) -> str:
    guides = trim_guides() if include_guides else ""
    return f"""<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"
     width="{CANVAS_W}mm" height="{CANVAS_H}mm" viewBox="0 0 {CANVAS_W} {CANVAS_H}">
  <title>ARQVEXA — Interior Design (Side 2)</title>
  <rect width="{CANVAS_W}" height="{CANVAS_H}" fill="#F5F0E8"/>
  {interior_visual()}
  {header_interior(logo_uri)}
  <text x="{BLEED + 44}" y="{BLEED + 19.2}" font-family="'Plus Jakarta Sans', system-ui, sans-serif"
        font-size="1.55" font-weight="600" fill="#C9A87C" letter-spacing="0.12em">INTERIOR DESIGN</text>
  {services_interior()}
  {contact_shalu()}
  {qr_block(qr_uri, BLEED + 72, BLEED + 35, 13.5, "#8B6914")}
  {guides}
</svg>
"""


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, url in URLS.items():
        png = generate_qr_png(name, url)
        verify_qr(png, url)
        print(f"OK QR {name} -> {url}")

    asif_uri = png_data_uri(ASSETS / "whatsapp-asif.png")
    shalu_uri = png_data_uri(ASSETS / "whatsapp-shalu.png")
    logo_it_uri = svg_data_uri(LOGO_IT)
    logo_interior_uri = svg_data_uri(LOGO_INTERIOR)

    (OUT / "side-1-it-development.svg").write_text(
        side_it(asif_uri, logo_it_uri, include_guides=True), encoding="utf-8"
    )
    (OUT / "side-2-interior-design.svg").write_text(
        side_interior(shalu_uri, logo_interior_uri, include_guides=True), encoding="utf-8"
    )
    (OUT / "side-1-it-development-print.svg").write_text(
        side_it(asif_uri, logo_it_uri, include_guides=False), encoding="utf-8"
    )
    (OUT / "side-2-interior-design-print.svg").write_text(
        side_interior(shalu_uri, logo_interior_uri, include_guides=False), encoding="utf-8"
    )
    print(f"Wrote {OUT / 'side-1-it-development.svg'}")
    print(f"Wrote {OUT / 'side-2-interior-design.svg'}")
    print(f"Wrote {OUT / 'side-1-it-development-print.svg'} (no trim guides)")
    print(f"Wrote {OUT / 'side-2-interior-design-print.svg'} (no trim guides)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
