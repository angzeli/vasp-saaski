#!/usr/bin/env python3
"""Tests of scripts/make-binary-manifest.py that need no relink or port checkout."""
import importlib.util
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location('make_binary_manifest', ROOT / 'scripts/make-binary-manifest.py')
manifest = importlib.util.module_from_spec(spec)
spec.loader.exec_module(manifest)


class BackendName(unittest.TestCase):
    def test_backend_name_is_the_runner_contract_name(self):
        # The port runner refuses any other name (#35); the contract's manifest example pins it.
        contract = (ROOT / 'docs/CONTRACT-v0.3.md').read_text()
        self.assertEqual(manifest.RUNNER_BACKEND_NAME, 'vasp-metal-backend')
        self.assertIn(f'"backend": {{"name": "{manifest.RUNNER_BACKEND_NAME}"', contract)


if __name__ == '__main__':
    unittest.main()
