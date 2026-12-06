#!/usr/bin/env python3
"""Write the demo's XLIFF resources from scripts/strings.py.

    python3 scripts/build_localisation.py

One file per language under Resources/<lang>.lproj/ -- the application
resources folder sits beside Project/, which is what /RESOURCES/ and
Localized string resolve against (verified with tool4d 21.2). Both languages are
written, source included: 4D cannot switch to a language whose .lproj folder
is missing, and the ID-based entries have to exist in every language or the
`:xliff:` reference renders as a raw token.

Every entry is a standalone <trans-unit> with an explicit id, which is what
`:xliff:ID` and Localized string look up. Object-name matching is not used: an
explicit id survives an object rename.
"""

from __future__ import annotations

import pathlib
import xml.sax.saxutils as sax

from strings import STRINGS

ROOT = pathlib.Path(__file__).resolve().parent.parent
RESOURCES = ROOT / "Resources"

HEADER = """<?xml version="1.0" encoding="UTF-8"?>
<xliff xmlns="urn:oasis:names:tc:xliff:document:1.2" version="1.2">
	<file source-language="{source}" target-language="{target}" original="docling-4d-demo" datatype="plaintext">
		<body>
"""

FOOTER = """		</body>
	</file>
</xliff>
"""


def build(language: str, target: str) -> pathlib.Path:
    lines = [HEADER.format(source="en", target=target)]
    for key, (english, japanese) in STRINGS.items():
        value = japanese if target == "ja" else english
        lines.append('\t\t\t<trans-unit id="{k}" resname="{k}">\n'.format(k=key))
        lines.append("\t\t\t\t<source>{0}</source>\n".format(sax.escape(english)))
        lines.append("\t\t\t\t<target>{0}</target>\n".format(sax.escape(value)))
        lines.append("\t\t\t</trans-unit>\n")
    lines.append(FOOTER)

    folder = RESOURCES / "{0}.lproj".format(language)
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / "demo{0}.xlf".format(language.upper())
    path.write_text("".join(lines), encoding="utf-8")
    return path


if __name__ == "__main__":
    for language, target in (("en", "en"), ("ja", "ja")):
        path = build(language, target)
        print("wrote {0} ({1} entries)".format(path.relative_to(ROOT), len(STRINGS)))
