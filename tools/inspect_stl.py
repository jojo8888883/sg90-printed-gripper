"""Read binary STL, report bounds, and check that each edge has two opposite uses."""
import argparse
from collections import Counter
from math import isfinite
from pathlib import Path
import struct

FACET = struct.Struct("<12fH")


def mesh_info(data):
    if len(data) < 84:
        raise ValueError("truncated STL")
    n = struct.unpack_from("<I", data, 80)[0]
    if not n or len(data) != 84 + n*FACET.size:
        raise ValueError("empty or invalid binary STL length")
    directed = Counter()
    volume6 = 0.
    for f in FACET.iter_unpack(data[84:]):
        a, b, c = f[3:6], f[6:9], f[9:12]
        if not all(map(isfinite, (*a, *b, *c))):
            raise ValueError("non-finite vertex")
        u, v = [x-y for x, y in zip(b, a)], [x-y for x, y in zip(c, a)]
        normal = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
        if not any(normal):
            raise ValueError("degenerate triangle")
        volume6 += sum(x*y for x, y in zip(a, normal))
        directed.update(((a, b), (b, c), (c, a)))
    if any(count != 1 or directed[b, a] != 1 for (a, b), count in directed.items()):
        raise ValueError("open, duplicated or inconsistent edge")
    if volume6 <= 0:
        raise ValueError("expected positive signed volume")
    axes = list(zip(*(p for p, _ in directed)))
    return n, tuple(max(dim)-min(dim) for dim in axes), volume6/6


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("parts", type=Path, nargs="+")
    for part in cli.parse_args().parts:
        faces, size, volume = mesh_info(part.read_bytes())
        print(part.name, "x".join(f"{d:.3f}" for d in size), "mm",
              f"{volume:.2f} mm^3", faces, "triangles, edge check passed")
