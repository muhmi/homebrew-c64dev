import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

SPEC = importlib.util.spec_from_file_location("bump", Path(__file__).with_name("bump.py"))
bump = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(bump)

SHA = "9d839f2fcf9b25b85e83320381022cc4539556df"
DATA = b"verified native archive"
DIGEST = hashlib.sha256(DATA).hexdigest()


def sha_release(names):
    tag = "c64dev-" + SHA
    return {"tag_name": tag, "published_at": "2026-12-02T23:07:52Z", "assets": [
        {"name": name, "digest": "sha256:" + DIGEST,
         "browser_download_url": f"https://github.com/muhmi/c64tools/releases/download/{tag}/{name}"}
        for name in names]}


# The state on 2026-12-02: GitHub's Latest was an asset-less June release
# while the CI sha's release carried the archives.
STALE_LATEST = {"tag_name": "c64dev-audio-fix-2e74d0c", "published_at": "2026-06-03T14:39:08Z", "assets": []}
COMPLETE = sha_release([f"c64dev-{SHA}-{triple}.tar.gz"
                        for triple in ("aarch64-macos", "aarch64-linux-gnu", "x86_64-linux-gnu")])


class BumpTests(unittest.TestCase):
    def bump(self, releases, sha=SHA, data=DATA):
        def metadata(args, **kwargs):
            endpoint = args[-1]
            if endpoint == "repos/muhmi/c64tools/releases/latest":
                return json.dumps(STALE_LATEST)
            prefix = "repos/muhmi/c64tools/releases/tags/"
            if endpoint.startswith(prefix) and endpoint[len(prefix):] in releases:
                return json.dumps(releases[endpoint[len(prefix):]])
            raise subprocess.CalledProcessError(1, args, output='{"message":"Not Found","status":"404"}')

        def download(args, **kwargs):
            Path(args[args.index("--output") + 1]).write_bytes(data)

        with tempfile.TemporaryDirectory() as temporary:
            formula = Path(temporary) / "c64dev.rb"
            original = (Path(__file__).resolve().parents[1] / "Formula/c64dev.rb").read_text()
            formula.write_text(original)
            with patch.object(bump, "FORMULA_PATH", formula), \
                    patch.object(bump.subprocess, "check_output", side_effect=metadata), \
                    patch.object(bump.subprocess, "run", side_effect=download):
                try:
                    bump.bump(sha)
                finally:
                    self.result = formula.read_text()
            self.original = original

    def test_bump_targets_the_ci_sha_release_not_github_latest(self):
        self.bump({"c64dev-" + SHA: COMPLETE})
        self.assertIn(f'url "https://github.com/muhmi/c64tools/releases/download/c64dev-{SHA}/'
                      f'c64dev-{SHA}-aarch64-macos.tar.gz"', self.result)
        self.assertIn('version "20261202.230752"', self.result)
        self.assertIn('sha256 "' + DIGEST + '"', self.result)

    def test_missing_release_names_the_tag(self):
        with self.assertRaisesRegex(SystemExit, f"release c64dev-{SHA} not found"):
            self.bump({})
        self.assertEqual(self.result, self.original)

    def test_missing_macos_asset_names_the_asset(self):
        with self.assertRaisesRegex(SystemExit, f"has no asset c64dev-{SHA}-aarch64-macos.tar.gz"):
            self.bump({"c64dev-" + SHA: sha_release([f"c64dev-{SHA}-x86_64-linux-gnu.tar.gz"])})
        self.assertEqual(self.result, self.original)

    def test_digest_mismatch_leaves_formula_untouched(self):
        with self.assertRaisesRegex(SystemExit, "digest"):
            self.bump({"c64dev-" + SHA: COMPLETE}, data=b"tampered")
        self.assertEqual(self.result, self.original)

    def test_sha_must_be_a_full_commit(self):
        with self.assertRaisesRegex(SystemExit, "full lowercase commit sha"):
            self.bump({}, sha=SHA[:7])


if __name__ == "__main__":
    unittest.main()
