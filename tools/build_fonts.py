#!/usr/bin/env python3
"""Tạo font pixel 8-bit rút gọn (subset) cho toàn bộ chữ trong game.

- Galmuri11 / GalmuriMono11 (OFL): Latin, tiếng Việt, Nhật, Hàn + phần lớn chữ Hán.
- Fusion Pixel 12px (OFL): bù các chữ Hán Trung (giản/phồn) Galmuri còn thiếu.
  Font này có Reserved Font Name nên bản rút gọn được đổi tên "Flappy Pixel CJK".
- Tiếng Thái giữ assets/fonts/NotoSansThai-Medium.ttf (không có font pixel phù hợp).

Script quét mọi chuỗi trong scripts/ và tools/ để lấy đúng ký tự cần.
Chạy lại khi sửa/thêm bản dịch (cần: pip install fonttools brotli):
    python3 tools/build_fonts.py
"""
import io
import pathlib
import re
import tarfile
import urllib.request

from fontTools import subset
from fontTools.merge import Merger
from fontTools.ttLib import TTFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "assets/fonts"

GALMURI_TGZ = "https://registry.npmjs.org/galmuri/-/galmuri-2.40.3.tgz"
FUSION_TGZ = [
    "https://registry.npmjs.org/@fontsource/fusion-pixel-12px-proportional-sc/-/"
    "fusion-pixel-12px-proportional-sc-5.3.0.tgz",
    "https://registry.npmjs.org/@fontsource/fusion-pixel-12px-proportional-tc/-/"
    "fusion-pixel-12px-proportional-tc-5.3.0.tgz",
]
FUSION_NAME = "Flappy Pixel CJK"

# Luôn giữ: ASCII, Latin-1, Latin mở rộng, dấu tiếng Việt, dấu câu, mũi tên, hình khối, dấu câu CJK
BASE_RANGES = [
    (0x20, 0x7E), (0xA0, 0xFF), (0x100, 0x17F), (0x1A0, 0x1B0), (0x300, 0x323),
    (0x1EA0, 0x1EF9), (0x2000, 0x206F), (0x2190, 0x21FF), (0x25A0, 0x25FF),
    (0x2600, 0x26FF), (0x3000, 0x303F), (0xFF01, 0xFF5E),
]


def is_thai(cp: int) -> bool:
    return 0x0E00 <= cp <= 0x0E7F


def text_codepoints() -> set[int]:
    cps = set()
    for folder in ("scripts", "tools"):
        for path in (ROOT / folder).rglob("*.gd"):
            for s in re.findall(r'"((?:[^"\\]|\\.)*)"', path.read_text(encoding="utf-8")):
                cps |= {ord(ch) for ch in s if ord(ch) >= 0x20 and not is_thai(ord(ch))}
    return cps


def fetch_tgz(url: str) -> tarfile.TarFile:
    with urllib.request.urlopen(url, timeout=60) as resp:
        return tarfile.open(fileobj=io.BytesIO(resp.read()), mode="r:gz")


def read_member(tar: tarfile.TarFile, name: str) -> bytes:
    return tar.extractfile(tar.getmember(name)).read()


def subset_font(font: TTFont, cps: set[int]) -> TTFont:
    opts = subset.Options()
    opts.layout_features = []
    opts.notdef_outline = True
    opts.name_IDs = ["*"]
    opts.flavor = None
    sub = subset.Subsetter(opts)
    sub.populate(unicodes=cps)
    sub.subset(font)
    font.flavor = None
    return font


def rename(font: TTFont, family: str) -> None:
    name = font["name"]
    for rec in list(name.names):
        if rec.nameID in (1, 3, 4, 6, 16, 17, 21, 22):
            name.removeNames(nameID=rec.nameID)
    ps = family.replace(" ", "") + "-Regular"
    for nid, val in ((1, family), (2, "Regular"), (3, ps), (4, family), (6, ps)):
        name.setName(val, nid, 3, 1, 0x409)
        name.setName(val, nid, 1, 0, 0)


def save(font: TTFont, filename: str) -> set[int]:
    out = OUT_DIR / filename
    font.save(out)
    print(f"OK {filename}: {len(font.getBestCmap())} ký tự -> {out.stat().st_size // 1024} KB")
    return set(font.getBestCmap())


def main() -> None:
    text = text_codepoints()
    cps = text | {cp for lo, hi in BASE_RANGES for cp in range(lo, hi + 1)}
    galmuri = fetch_tgz(GALMURI_TGZ)
    regular = save(subset_font(TTFont(io.BytesIO(read_member(galmuri, "package/dist/Galmuri11.ttf"))), cps),
                   "Galmuri11-subset.ttf")
    save(subset_font(TTFont(io.BytesIO(read_member(galmuri, "package/dist/GalmuriMono11.ttf"))), cps),
         "GalmuriMono11-subset.ttf")
    (OUT_DIR / "OFL-Galmuri.txt").write_bytes(read_member(galmuri, "package/dist/LICENSE.txt"))

    # Chữ Galmuri còn thiếu (chủ yếu chữ Hán Trung) lấy từ Fusion Pixel
    missing = {cp for cp in text if cp not in regular}
    parts = []
    license_text = None
    for url in FUSION_TGZ:
        if not missing:
            break
        tar = fetch_tgz(url)
        for m in tar.getmembers():
            if m.name.endswith("/LICENSE") and license_text is None:
                license_text = read_member(tar, m.name)
            if not m.name.endswith("-400-normal.woff2") or not missing:
                continue
            font = TTFont(io.BytesIO(read_member(tar, m.name)))
            hit = missing & set(font.getBestCmap())
            if hit:
                parts.append(subset_font(font, hit))
                missing -= hit
    if missing:
        print("CẢNH BÁO: vẫn thiếu", "".join(chr(cp) for cp in sorted(missing)))
    if parts:
        tmp = []
        for i, p in enumerate(parts):
            path = OUT_DIR / f".fusion_part_{i}.ttf"
            p.save(path)
            tmp.append(str(path))
        merged = Merger().merge(tmp) if len(tmp) > 1 else TTFont(tmp[0])
        for path in tmp:
            pathlib.Path(path).unlink()
        rename(merged, FUSION_NAME)
        save(merged, "FlappyPixelCJK-subset.ttf")
        if license_text:
            (OUT_DIR / "OFL-FusionPixel.txt").write_bytes(license_text)


if __name__ == "__main__":
    main()
