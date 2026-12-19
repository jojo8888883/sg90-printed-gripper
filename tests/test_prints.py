import struct
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from tools.fetch_bases import fetch
from tools.inspect_stl import mesh_info

ROOT = Path(__file__).resolve().parents[1]


class PrintChecks(unittest.TestCase):
    def test_original_sizes_and_edge_pairs(self):
        expected = {"hub-A": (19.05, 8, 4.4), "hub-B": (18.30, 8, 4.4),
                    "concept-body": (76.5, 37.5, 17), "concept-jaw": (54.8, 21.6, 4.2)}
        for name, dims in expected.items():
            with self.subTest(name=name):
                data = (ROOT / "prints" / f"{name}.stl").read_bytes()
                n, size, volume = mesh_info(data)
                self.assertGreater(n, 0)
                self.assertGreater(volume, 0)
                for measured, designed in zip(size, dims):
                    self.assertAlmostEqual(measured, designed, delta=.001)

    def test_reject_empty_or_open(self):
        with self.assertRaises(ValueError):
            mesh_info(bytes(84))
        single = struct.pack("<12fH", 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0)
        with self.assertRaisesRegex(ValueError, "edge"):
            mesh_info(bytes(80) + struct.pack("<I", 1) + single)

    def test_bad_reference_is_never_replaced(self):
        with TemporaryDirectory() as directory:
            part = Path(directory) / "Finger.STL"
            part.write_bytes(b"different")
            with self.assertRaises(ValueError):
                fetch(part.parent)
            self.assertEqual(part.read_bytes(), b"different")
