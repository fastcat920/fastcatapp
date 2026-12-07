#!/usr/bin/env python3
"""Synchronize native visual references from Flutter; never reads build secrets."""
import argparse
import json
import pathlib
import re
import shutil

ROOT = pathlib.Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--flutter", default="/opt/homebrew/share/flutter")
args = parser.parse_args()
flutter = pathlib.Path(args.flutter)
out = ROOT / "ios/Native/FlutterUI"
out.mkdir(exist_ok=True)
icons = (flutter / "packages/flutter/lib/src/material/icons.dart").read_text()
glyphs = {name: int(value, 16) for name, value in re.findall(
    r"static const IconData\s+(\w+)\s*=\s*IconData\(\s*0x([0-9a-f]+)", icons)}
(out / "icons.json").write_text(json.dumps(glyphs, sort_keys=True), encoding="utf-8")
for locale in ["en", "zh_CN"]:
    source = (ROOT / f"lib/l10n/intl/messages_{locale}.dart").read_text()
    texts = {}
    for key, literal in re.findall(r'"(\w+)"\s*:\s*MessageLookupByLibrary.simpleMessage\(\s*("(?:\\.|[^"\\])*")\s*,?\s*\)', source):
        try:
            texts[key] = json.loads(literal.replace(r"\$", "$"))
        except json.JSONDecodeError:
            pass
    templates = {}
    for method, args, literal in re.findall(r'static String (m\d+)\(([^)]*)\)\s*=>\s*("(?:\\.|[^"\\])*")\s*;', source):
        try:
            value = json.loads(literal.replace(r"\$", "$"))
        except json.JSONDecodeError:
            continue
        for index, argument in enumerate(args.split(',')):
            name = argument.strip()
            value = re.sub(r'\$\{' + re.escape(name) + r'\}|\$' + re.escape(name) + r'\b', '{' + str(index) + '}', value)
        if '${' not in value:
            templates[method] = value
    for key, method in re.findall(r'"(\w+)"\s*:\s*(m\d+)\b', source):
        if method in templates:
            texts[key] = templates[method]
    (out / f"{locale}.json").write_text(json.dumps(texts, ensure_ascii=False, sort_keys=True), encoding="utf-8")
    print(f"{locale}: {len(texts)} translations and simple templates")
font_dir = flutter / "bin/cache/artifacts/material_fonts"
for name in ["MaterialIcons-Regular.otf", "MaterialIcons_LICENSE.txt"]:
    shutil.copy2(font_dir / name, out / name)
print(f"Material icons: {len(glyphs)} glyphs")
country_source = (ROOT / "lib/fcboard/features/nodes/utils/node_country_resolver.dart").read_text()
countries = [dict(flag=flag, phrases=re.findall(r"'([^']+)'", phrases), codes=re.findall(r"'([^']+)'", codes))
             for flag, phrases, codes in re.findall(r"_CountryRule\(\s*'([^']+)'\s*,\s*\[([^]]+)\]\s*,\s*\[([^]]+)\]\s*\)", country_source, re.S)]
if not countries:
    raise RuntimeError("Flutter country rules were not found")
(out / "countries.json").write_text(json.dumps(countries, ensure_ascii=False), encoding="utf-8")
print(f"Country rules: {len(countries)}")
