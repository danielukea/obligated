import subprocess
import tempfile
import unittest
from pathlib import Path


class StorageTest(unittest.TestCase):
    def test_save(self):
        """notes#save/confirmed [storage]"""
        with tempfile.TemporaryDirectory() as directory:
            file = Path(directory) / "note"
            subprocess.run(["./save", file, "Milk"], capture_output=True, check=True)
            self.assertEqual(file.read_text(), "Milk\n")
