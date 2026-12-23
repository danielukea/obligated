import subprocess
import unittest


class ShippingTest(unittest.TestCase):
    def test_below(self):
        """shop#quote/below"""
        self.assertEqual(subprocess.check_output(["./shipping", "4999"]), b"500\n")

    def test_threshold(self):
        """shop#quote/threshold"""
        self.assertEqual(subprocess.check_output(["./shipping", "5000"]), b"0\n")
