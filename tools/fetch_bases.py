"""Fetch just the two GrippyBot reference parts for local OpenSCAD use."""
import hashlib
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "cad" / "upstream"
REV = "c33eca37e4c51a27ef3c9c65b102371f167b0f1b"
BASE = f"https://raw.githubusercontent.com/AryanMadhavVerma/grippybot/{REV}/assembly/stl/"
HASHES = {
    "Finger.STL": "1219007b02bf44f5d55eb9821b4ea65a580e5a796663cdae33a5cf22d79c939f",
    "GripperArm.STL": "d8bc6fce702ac1fdc8316bc028230a9e69e47247de14c5ec62e2804bd28014aa",
}


def fetch(target=ROOT):
    target.mkdir(parents=True, exist_ok=True)
    for name, digest in HASHES.items():
        path = target / name
        if path.exists():
            data = path.read_bytes()
        else:
            with urllib.request.urlopen(BASE + name, timeout=30) as response:
                data = response.read()
        if hashlib.sha256(data).hexdigest() != digest:
            raise ValueError(f"Unexpected {name} contents. No local file was overwritten.")
        if not path.exists():
            with path.open("xb") as stream:
                stream.write(data)
        print(name, "SHA-256 verified")


if __name__ == "__main__":
    fetch()
