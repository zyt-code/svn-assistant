#!/usr/bin/env python3
import argparse
import sys
import xml.etree.ElementTree as ET
from typing import Optional


def load_xml(path: Optional[str]) -> ET.Element:
    if path:
        tree = ET.parse(path)
        return tree.getroot()
    return ET.fromstring(sys.stdin.read())


def first_line(text: str) -> str:
    text = (text or "").strip()
    if not text:
        return "(no message)"
    return text.splitlines()[0]


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Parse svn log --xml into a short markdown summary."
    )
    parser.add_argument("--input", help="Path to an svn log XML file. Defaults to stdin.")
    parser.add_argument("--limit", type=int, default=20, help="Maximum entries to print.")
    args = parser.parse_args()

    root = load_xml(args.input)
    entries = root.findall("logentry")[: args.limit]

    print("# SVN Log Summary")
    print()
    for entry in entries:
        revision = entry.attrib.get("revision", "?")
        author = entry.findtext("author", default="unknown")
        date = entry.findtext("date", default="unknown-date")
        msg = first_line(entry.findtext("msg", default=""))
        print(f"- r{revision} | {author} | {date} | {msg}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
