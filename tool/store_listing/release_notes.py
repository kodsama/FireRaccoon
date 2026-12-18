"""Splits the release notes into the per-language files fastlane reads.

  python3 tool/store_listing/release_notes.py

The notes for the coming release live in one file, stores/text/play/
release_notes.txt, in the format the Play Console's release notes box takes,
so the same file can be pasted there:

  <en-US>
  What changed.
  </en-US>
  <fr-FR>
  Ce qui a changé.
  </fr-FR>

This writes fastlane/metadata/android/<locale>/changelogs/<build>.txt for each
block (ignored by git), for the build number in pubspec.yaml. A block
for a language the listing does not have, a listing language with no block, or
notes over Play's 500 characters stop it.
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
METADATA = ROOT / "fastlane" / "metadata" / "android"
NOTES = ROOT / "stores" / "text" / "play" / "release_notes.txt"


def pubspec_build():
    version = re.search(r"^version:\s*\S+\+(\d+)\s*$", (ROOT / "pubspec.yaml").read_text(), re.M)
    if not version:
        sys.exit("pubspec.yaml has no build number after '+'")
    return version.group(1)


def main():
    build = pubspec_build()
    source = NOTES

    blocks = dict(re.findall(r"<([a-zA-Z-]+)>\n(.*?)\n</\1>", source.read_text(), re.S))
    listing = {path.name for path in METADATA.iterdir() if path.is_dir()}
    problems = [f"no listing for <{locale}>" for locale in sorted(blocks.keys() - listing)]
    problems += [f"no notes for {locale}" for locale in sorted(listing - blocks.keys())]
    problems += [
        f"{locale} notes are {len(text)} characters, over Play's 500"
        for locale, text in blocks.items()
        if len(text) > 500
    ]
    if problems:
        sys.exit(f"{source.relative_to(ROOT)}: " + "; ".join(problems))

    for locale, text in blocks.items():
        target = METADATA / locale / "changelogs" / f"{build}.txt"
        target.parent.mkdir(exist_ok=True)
        target.write_text(text.strip() + "\n")
    print(f"build {build}: notes for {', '.join(sorted(blocks))}")


if __name__ == "__main__":
    main()
