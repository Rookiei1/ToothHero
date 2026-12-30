#!/usr/bin/env python3
"""Validates ToothHero 9-language catalogs, dental case presets, PrivacyInfo, and 1024x1024 opaque AppIcon."""
import json
import re
import struct
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
APP_DIR = ROOT / "ToothHero"
LOCALES = ["en", "zh-Hans", "zh-Hant", "ja", "ko", "ar", "es", "fr", "de"]


def check_icon():
    icon = APP_DIR / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon.png"
    assert icon.exists(), f"Missing icon: {icon}"
    data = icon.read_bytes()
    assert data[:8] == b"\x89PNG\r\n\x1a\n", "AppIcon.png is not a valid PNG"
    w, h = struct.unpack(">II", data[16:24])
    color_type = data[25]
    assert (w, h) == (1024, 1024), f"Expected 1024x1024 icon, got {w}x{h}"
    assert color_type == 2, f"Expected opaque RGB PNG (color_type=2), got {color_type}"
    print(f"[OK] AppIcon.png verified ({w}x{h}, opaque RGB)")


def check_privacy_info():
    p = APP_DIR / "PrivacyInfo.xcprivacy"
    assert p.exists(), "Missing PrivacyInfo.xcprivacy"
    ET.parse(p)
    print("[OK] PrivacyInfo.xcprivacy valid XML")


def check_storekit():
    sk = APP_DIR / "Resources" / "ToothHero.storekit"
    assert sk.exists(), "Missing ToothHero.storekit"
    data = json.loads(sk.read_text(encoding="utf-8"))
    ids = [p["productID"] for p in data.get("products", [])]
    assert "com.rookiei1.toothhero.pro" in ids, "Missing pro productID in storekit config"
    print(f"[OK] ToothHero.storekit verified ({ids})")


def check_localizations():
    loc_path = APP_DIR / "Localizable.xcstrings"
    info_path = APP_DIR / "InfoPlist.xcstrings"
    assert loc_path.exists(), "Missing Localizable.xcstrings"
    assert info_path.exists(), "Missing InfoPlist.xcstrings"

    catalog = json.loads(loc_path.read_text(encoding="utf-8"))
    strings = catalog["strings"]

    # Every key must have non-empty strings across all 9 locales
    for key, entry in strings.items():
        locs = entry.get("localizations", {})
        for loc in LOCALES:
            val = locs.get(loc, {}).get("stringUnit", {}).get("value", "")
            assert val.strip(), f"Missing/empty translation for key='{key}' locale='{loc}'"

    # Scan Swift files for L10n.tr("..."), L10n.format("..."), and known *Key properties
    referenced_keys = set()
    tr_pat = re.compile(r'L10n\.(?:tr|format)\(\s*"([^"]+)"')
    key_prop_pat = re.compile(
        r'(?:nameKey|titleKey|storyKey|scienceTakeawayKey|badgeTitleKey|'
        r'medicalTermKey|analogyKey|detailKey|promptKey|explainKey|textKey)\s*:\s*"([^"]+)"'
    )
    quoted_key_pat = re.compile(r'"((?:tip|quiz|sim|paywall|parents|gate|clinic|lobby|lab|badges|anatomy|brush|tab)\.[a-z0-9_.]+)"')

    for swift_file in APP_DIR.rglob("*.swift"):
        txt = swift_file.read_text(encoding="utf-8")
        for pat in (tr_pat, key_prop_pat, quoted_key_pat):
            referenced_keys.update(pat.findall(txt))

    # Also verify dynamically constructed tool.* / tooth.kind.* / sim.food.* keys
    tools = [
        "disclosingDye", "xrayScanner", "electricBrush", "suctionTube",
        "ultrasonicScaler", "gentleDrill", "resinFiller", "curingLight",
        "numbingGel", "gentleExtractor", "fluorideBrush", "soothingRinse",
    ]
    for t in tools:
        referenced_keys.add(f"tool.{t}.name")
        referenced_keys.add(f"tool.{t}.hint")
    for k in ("centralIncisor", "lateralIncisor", "canine", "primaryMolar", "sixYearMolar"):
        referenced_keys.add(f"tooth.kind.{k}")
    for f in ("lollipop", "soda", "apple", "water"):
        referenced_keys.add(f"sim.food.{f}")

    missing = sorted(k for k in referenced_keys if k not in strings)
    assert not missing, f"Missing localization keys referenced in Swift code: {missing}"

    info_cat = json.loads(info_path.read_text(encoding="utf-8"))
    for k in ("CFBundleDisplayName", "CFBundleName"):
        for loc in LOCALES:
            val = info_cat["strings"][k]["localizations"][loc]["stringUnit"]["value"]
            assert val.strip(), f"Empty InfoPlist value for {k}/{loc}"

    print(f"[OK] Verified {len(referenced_keys)} referenced keys & {len(strings)} catalog entries across {len(LOCALES)} locales")


def check_case_presets():
    src = (APP_DIR / "Models" / "ClinicCatalog.swift").read_text(encoding="utf-8")
    valid_ids = {f"{p}{i}" for p in ("U", "L") for i in range(0, 12)}
    used_ids = set(re.findall(r'ToothPreset\(\s*toothID:\s*"([^"]+)"', src))
    invalid = sorted(used_ids - valid_ids)
    assert not invalid, f"Invalid toothIDs in ClinicCatalog: {invalid}"
    case_ids = re.findall(r'id:\s*"(case_[a-z]+)"', src)
    assert len(case_ids) == 8, f"Expected 8 cases, found {len(case_ids)}"
    print(f"[OK] Verified {len(case_ids)} animal cases & {len(used_ids)} valid pediatric tooth presets")


def main():
    check_icon()
    check_privacy_info()
    check_storekit()
    check_localizations()
    check_case_presets()
    print("ALL TOOTHHERO VALIDATIONS PASSED.")


if __name__ == "__main__":
    main()
