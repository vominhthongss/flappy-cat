#!/usr/bin/env python3
"""Tạo font rút gọn (subset) cho tiếng Nhật, Trung Phồn, Trung Giản, Hàn từ Google Fonts.

Script đọc trực tiếp toàn bộ ký tự trong scripts/i18n.gd để tải đúng subset TTF
(nhẹ vài chục KB, đảm bảo 0 ô vuông trên Web/Android/iOS).
Font Thái dùng bản đầy đủ assets/fonts/NotoSansThai-Medium.ttf (38 KB).

Cách chạy lại khi sửa/thêm bản dịch:
    python3 tools/build_fonts.py
"""
import pathlib
import re
import urllib.parse
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
I18N_PATH = ROOT / "scripts/i18n.gd"
OUT_DIR = ROOT / "assets/fonts"

FAMILIES = {
    "ja": ("Noto Sans JP", "NotoSansJP-Bold-subset.ttf"),
    "zh_TW": ("Noto Sans TC", "NotoSansTC-Bold-subset.ttf"),
    "zh_CN": ("Noto Sans SC", "NotoSansSC-Bold-subset.ttf"),
    "ko": ("Noto Sans KR", "NotoSansKR-Bold-subset.ttf"),
}

EXTRA_COMMON = "▶·！？：，。、「」（）…—0123456789%+-日本語繁體中文简体中文한국어"

# User-Agent hỗ trợ TrueType (chưa hỗ trợ woff/woff2) để Google Fonts trả về file .ttf trực tiếp
UA = "Mozilla/5.0 (Linux; U; Android 2.2; en-us) AppleWebKit/533.1 (KHTML, like Gecko) Version/4.0 Mobile Safari/533.1"


def extract_block_chars(src: str, lang: str) -> str:
    pattern = rf'"{re.escape(lang)}":\s*\{{(.*?)\n\t\}},'
    m = re.search(pattern, src, flags=re.S)
    if not m:
        raise RuntimeError(f"Không tìm thấy block ngôn ngữ '{lang}' trong {I18N_PATH}")
    block = m.group(1)
    # Lấy tất cả chuỗi nằm trong dấu ngoặc kép
    strings = re.findall(r'"([^"]*)"', block)
    chars = set(EXTRA_COMMON)
    for s in strings:
        for ch in s:
            if ord(ch) >= 0x20:
                chars.add(ch)
    return "".join(sorted(chars))


def download_subset(family: str, text: str, out_file: pathlib.Path) -> None:
    qs = urllib.parse.urlencode({
        "family": f"{family}:wght@700",
        "text": text,
    })
    css_url = f"https://fonts.googleapis.com/css2?{qs}"
    req = urllib.request.Request(css_url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=30) as resp:
        css = resp.read().decode("utf-8")
    urls = re.findall(r"url\((https://[^)]+)\)", css)
    if not urls:
        raise RuntimeError(f"Không tìm thấy URL font trong CSS của {family}:\n{css[:400]}")
    font_url = urls[0]
    req2 = urllib.request.Request(font_url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req2, timeout=30) as resp:
        data = resp.read()
    magic = data[:4]
    if magic not in (b"\x00\x01\x00\x00", b"OTTO", b"true"):
        raise RuntimeError(f"File tải về cho {family} không phải TTF/OTF (magic={magic!r})")
    out_file.write_bytes(data)
    print(f"OK {out_file.name}: {len(text)} ký tự -> {len(data) // 1024} KB (magic={magic!r})")


def main() -> None:
    src = I18N_PATH.read_text(encoding="utf-8")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for lang, (family, filename) in FAMILIES.items():
        chars = extract_block_chars(src, lang)
        download_subset(family, chars, OUT_DIR / filename)


if __name__ == "__main__":
    main()
