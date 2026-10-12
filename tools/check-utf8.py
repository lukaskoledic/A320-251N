"""Fail if any of the given files is not valid UTF-8.

Usage: python tools/check-utf8.py FILE [FILE ...]
"""
import sys


def main(paths):
    status = 0
    for path in paths:
        with open(path, "rb") as f:
            data = f.read()
        try:
            data.decode("utf-8")
        except UnicodeDecodeError as e:
            line = data.count(b"\n", 0, e.start) + 1
            print(f"{path}:{line}: not UTF-8 ({e.reason}, byte 0x{data[e.start]:02x})")
            status = 1
    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
