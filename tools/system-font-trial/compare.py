# SPDX-License-Identifier: Apache-2.0
"""Compare the public SystemFontMetrics baseline to FreeType candidate faces.

The golden record contract and measurement assumptions are documented in
docs/spec/UIKit/system-font-trial.md.
"""
import argparse
import json
import math
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
STYLES = ("title", "headline", "callout", "caption", "caption2", "footnote", "body")
STRINGS = ("Countries", "United States", "Population: 123,456,789", "WWW iii", "AV To office", "São Paulo")
METRICS = ("ascender", "descender", "lineHeight")


def number(value):
    if type(value) not in (int, float) or not math.isfinite(value):
        raise ValueError(f"expected finite number, got {value!r}")
    return value


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate JSON key: {key}")
        result[key] = value
    return result


def load_golden(directory, style):
    path = directory / f"{style}.json"
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"expected regular golden file: {path}")
    golden = json.loads(path.read_text(), object_pairs_hook=unique_object)
    if (golden["probe"] != f"UIKit/SystemFontMetrics/{style}"
            or type(golden["schema"]) is not int or golden["schema"] != 1):
        raise ValueError(f"unexpected golden identity: {path}")
    records = {}
    for record in golden["records"]:
        key = record["key"]
        if key in records or record["kind"] != "value":
            raise ValueError(f"duplicate or unexpected record: {path}: {key}")
        records[key] = record["value"]
    if set(records) != {"pointSize", *METRICS, "strings", "sizes"}:
        raise ValueError(f"unexpected record keys: {path}")
    if records["strings"] != list(STRINGS):
        raise ValueError(f"unexpected strings: {path}")
    if not 1/64 <= number(records["pointSize"]) <= 1024:
        raise ValueError(f"invalid pointSize: {path}")
    for key in METRICS:
        number(records[key])
    if len(records["sizes"]) != len(STRINGS):
        raise ValueError(f"wrong size count: {path}")
    for pair in records["sizes"]:
        if len(pair) != 2 or any(number(v) < 0 for v in pair):
            raise ValueError(f"invalid measured size: {path}")
    return records


def measure(binary, font, size, string):
    result = subprocess.run([binary, font, str(size), *map(str, map(ord, string))],
                            check=True, capture_output=True, text=True)
    ascender, descender, height, width = map(float, result.stdout.split())
    return tuple(map(number, (ascender, descender, height, width)))


def comparison(actual, reference):
    delta = actual - reference
    size_pass = abs(delta) <= max(abs(reference) * 0.05, 2)
    return delta, size_pass


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("binary", type=Path)
    parser.add_argument("fonts", nargs="+", type=Path)
    args = parser.parse_args()
    directory = ROOT / "conformance/goldens/UIKit/SystemFontMetrics"
    if directory.is_symlink() or not directory.is_dir():
        raise ValueError(f"expected golden directory: {directory}")
    expected = {f"{style}.json" for style in STYLES}
    actual = {path.name for path in directory.iterdir()}
    if actual != expected:
        raise ValueError(f"golden entries missing: {sorted(expected - actual)}; unexpected: {sorted(actual - expected)}")
    references = {style: load_golden(directory, style) for style in STYLES}
    for font in args.fonts:
        if font.is_symlink() or not font.is_file():
            raise ValueError(f"expected regular font file: {font}")
        print(f"\n{font}\n")
        print("| Style | Point size | String | Ascender Δ | Descender Δ | Line height Δ | Width Δ | Height Δ | SystemFont size | Frame 1x | Frame 2x | Frame 3x |")
        print("|---|---:|---|---:|---:|---:|---:|---:|---|---|---|---|")
        totals = [0, 0, 0, 0]
        for style, reference in references.items():
            for string, (width, height) in zip(STRINGS, reference["sizes"], strict=True):
                a, d, h, w = measure(args.binary.resolve(), font, reference["pointSize"], string)
                metrics = [v - reference[k] for k, v in zip(METRICS, (a, d, h))]
                dw, pw = comparison(w, width)
                dh, ph = comparison(h, height)
                max_error = max(abs(dw), abs(dh))
                flags = [pw and ph, max_error <= 1, max_error <= 0.5, max_error <= 1/3]
                totals = [count + flag for count, flag in zip(totals, flags)]
                cells = [f"{v:+.4f}" for v in (*metrics, dw, dh)]
                cells += ["within" if flag else "outside" for flag in flags]
                print(f"| {style} | {reference['pointSize']} | {string} | " + " | ".join(cells) + " |")
        count = len(STYLES) * len(STRINGS)
        print("\nWithin tolerance (SystemFont, frame 1x, 2x, 3x): "
              + ", ".join(f"{total}/{count}" for total in totals))


if __name__ == "__main__":
    main()
