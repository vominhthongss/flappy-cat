#!/usr/bin/env python3
"""Tạo font rút gọn (subset) cho toàn bộ chữ trong game.

- Galmuri11 / GalmuriMono11 (OFL, pixel 8-bit): chỉ chữ Latin + tiếng Việt + ký hiệu.
- Noto Sans JP/TC/SC/KR Bold (OFL, Google Fonts): chữ Nhật, Hàn, Trung.
- Tiếng Thái giữ assets/fonts/NotoSansThai-Medium.ttf.

Script quét mọi chuỗi trong scripts/ và tools/ để lấy đúng ký tự cần.
Chạy lại khi sửa/thêm bản dịch (cần: pip install fonttools):
    python3 tools/build_fonts.py
"""
import io
import pathlib
import re
import tarfile
import urllib.parse
import urllib.request

from fontTools import subset
from fontTools.ttLib import TTFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "assets/fonts"
I18N_PATH = ROOT / "scripts/i18n.gd"

GALMURI_TGZ = "https://registry.npmjs.org/galmuri/-/galmuri-2.40.3.tgz"

NOTO_FAMILIES = {
    "ja": ("Noto Sans JP", "NotoSansJP-Bold-subset.ttf"),
    "zh_TW": ("Noto Sans TC", "NotoSansTC-Bold-subset.ttf"),
    "zh_CN": ("Noto Sans SC", "NotoSansSC-Bold-subset.ttf"),
    "ko": ("Noto Sans KR", "NotoSansKR-Bold-subset.ttf"),
}
NOTO_EXTRA = "▶·！？：，。、「」（）…—0123456789%+-日本語繁體中文简体中文한국어"
# User-Agent cũ để Google Fonts trả về file .ttf trực tiếp
UA = "Mozilla/5.0 (Linux; U; Android 2.2; en-us) AppleWebKit/533.1 (KHTML, like Gecko) Version/4.0 Mobile Safari/533.1"

# Galmuri luôn giữ: ASCII, Latin-1, Latin mở rộng, dấu tiếng Việt, dấu câu, mũi tên, hình khối
BASE_RANGES = [
    (0x20, 0x7E), (0xA0, 0xFF), (0x100, 0x17F), (0x1A0, 0x1B0), (0x300, 0x323),
    (0x1EA0, 0x1EF9), (0x2000, 0x206F), (0x2190, 0x21FF), (0x25A0, 0x25FF),
    (0x2600, 0x26FF),
]


def is_thai(cp: int) -> bool:
    return 0x0E00 <= cp <= 0x0E7F


def is_cjk(cp: int) -> bool:
    """Kana, Hangul, chữ Hán, dấu câu CJK và ký tự full-width -> để Noto vẽ."""
    return (0x1100 <= cp <= 0x11FF or 0x2E80 <= cp <= 0x9FFF or 0xA960 <= cp <= 0xA97F
            or 0xAC00 <= cp <= 0xD7FF or 0xF900 <= cp <= 0xFAFF or 0xFE30 <= cp <= 0xFE4F
            or 0xFF00 <= cp <= 0xFFEF)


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


def save(font: TTFont, filename: str) -> None:
    out = OUT_DIR / filename
    font.save(out)
    print(f"OK {filename}: {len(font.getBestCmap())} ký tự -> {out.stat().st_size // 1024} KB")


def lang_chars(src: str, lang: str, all_cjk: set[int]) -> str:
    m = re.search(rf'"{re.escape(lang)}":\s*\{{(.*?)\n\t\}},', src, flags=re.S)
    if not m:
        raise RuntimeError(f"Không tìm thấy block ngôn ngữ '{lang}' trong {I18N_PATH}")
    chars = set(NOTO_EXTRA) | {chr(cp) for cp in all_cjk}
    for s in re.findall(r'"([^"]*)"', m.group(1)):
        chars |= {ch for ch in s if ord(ch) >= 0x20}
    return "".join(sorted(chars))


def download_noto(family: str, text: str, filename: str) -> None:
    qs = urllib.parse.urlencode({"family": f"{family}:wght@700", "text": text})
    req = urllib.request.Request(f"https://fonts.googleapis.com/css2?{qs}", headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=30) as resp:
        css = resp.read().decode("utf-8")
    urls = re.findall(r"url\((https://[^)]+)\)", css)
    if not urls:
        raise RuntimeError(f"Không tìm thấy URL font trong CSS của {family}:\n{css[:400]}")
    req2 = urllib.request.Request(urls[0], headers={"User-Agent": UA})
    with urllib.request.urlopen(req2, timeout=30) as resp:
        data = resp.read()
    if data[:4] not in (b"\x00\x01\x00\x00", b"OTTO", b"true"):
        raise RuntimeError(f"File tải về cho {family} không phải TTF/OTF (magic={data[:4]!r})")
    (OUT_DIR / filename).write_bytes(data)
    print(f"OK {filename}: {len(text)} ký tự -> {len(data) // 1024} KB")


def main() -> None:
    text = text_codepoints()
    cjk = {cp for cp in text if is_cjk(cp)}
    cps = {cp for cp in text if not is_cjk(cp)} | {cp for lo, hi in BASE_RANGES for cp in range(lo, hi + 1)}

    galmuri = fetch_tgz(GALMURI_TGZ)
    for src_name, out_name in (("Galmuri11", "Galmuri11-subset.ttf"), ("GalmuriMono11", "GalmuriMono11-subset.ttf")):
        font = TTFont(io.BytesIO(read_member(galmuri, f"package/dist/{src_name}.ttf")))
        save(subset_font(font, cps), out_name)
    (OUT_DIR / "OFL-Galmuri.txt").write_bytes(read_member(galmuri, "package/dist/LICENSE.txt"))

    src = I18N_PATH.read_text(encoding="utf-8")
    for lang, (family, filename) in NOTO_FAMILIES.items():
        download_noto(family, lang_chars(src, lang, cjk), filename)


if __name__ == "__main__":
    main()
