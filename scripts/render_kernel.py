#!/usr/bin/env python3
"""Render the Combine kernelspec with the checkout's absolute launcher path."""

from __future__ import annotations

import json
import pathlib
import sys


def main() -> None:
    if len(sys.argv) != 4:
        raise SystemExit("usage: render_kernel.py TEMPLATE OUTPUT LAUNCHER")

    source = pathlib.Path(sys.argv[1])
    destination = pathlib.Path(sys.argv[2])
    launcher = sys.argv[3]

    payload = json.loads(source.read_text(encoding="utf-8"))
    payload["argv"][0] = launcher
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
