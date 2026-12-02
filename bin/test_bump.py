import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

SPEC = importlib.util.spec_from_file_location("bump", Path(__file__).with_name("bump.py"))
bump = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(bump)


class BumpTests(unittest.TestCase):
    def test_latest_designation_controls_version_and_downloaded_digest(self):
        data = b"verified native archive"
        digest = hashlib.sha256(data).hexdigest()
        asset = {"name": "c64dev-abcdef-aarch64-macos.tar.gz", "digest": "sha256:" + digest,
                 "browser_download_url": "https://github.com/muhmi/c64tools/releases/download/c64dev-abcdef/c64dev-abcdef-aarch64-macos.tar.gz"}
        release = {"tag_name": "c64dev-abcdef", "published_at": "2026-12-02T18:00:00Z", "assets": [asset]}

        def metadata(args, **kwargs):
            self.assertEqual(args, ["gh", "api", "repos/muhmi/c64tools/releases/latest"])
            return json.dumps(release)

        def download(args, **kwargs):
            Path(args[args.index("--output") + 1]).write_bytes(data)

        with tempfile.TemporaryDirectory() as temporary:
            formula = Path(temporary) / "c64dev.rb"
            original = (Path(__file__).resolve().parents[1] / "Formula/c64dev.rb").read_text()
            formula.write_text(original)
            with patch.object(bump, "FORMULA_PATH", formula), \
                    patch.object(bump.subprocess, "check_output", side_effect=metadata), \
                    patch.object(bump.subprocess, "run", side_effect=download):
                bump.main()
                self.assertIn('version "20261202.180000"', formula.read_text())
                self.assertIn('sha256 "' + digest + '"', formula.read_text())
                formula.write_text(original)
                asset["digest"] = "sha256:" + "0" * 64
                with self.assertRaisesRegex(ValueError, "digest"):
                    bump.main()
                self.assertEqual(formula.read_text(), original)


if __name__ == "__main__":
    unittest.main()
