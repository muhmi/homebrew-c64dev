import gzip
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import subprocess
import tarfile
import tempfile
import unittest
from unittest.mock import patch

SPEC = importlib.util.spec_from_file_location("bump", Path(__file__).with_name("bump.py"))
bump = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(bump)

SHA = "9d839f2fcf9b25b85e83320381022cc4539556df"
VERSION = "20261202.230752"
BINARY = b"verified native binary"
DIGEST = hashlib.sha256(BINARY).hexdigest()
BASE = "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/" + SHA


def bottle(binary, version=VERSION):
    stream = io.BytesIO()
    with gzip.GzipFile(fileobj=stream, mode="wb", mtime=0) as compressed, \
            tarfile.open(fileobj=compressed, mode="w") as archive:
        member = tarfile.TarInfo(f"c64dev/{version}/libexec/c64dev")
        member.size = len(binary)
        archive.addfile(member, io.BytesIO(binary))
    return stream.getvalue()


BOTTLE = bottle(BINARY)
SUMS = "".join(f"{DIGEST if triple == 'aarch64-macos' else 'f' * 64}  c64dev-{triple}\n"
               for triple in ("aarch64-linux-gnu", "aarch64-macos", "x86_64-linux-gnu")).encode()


class BumpTests(unittest.TestCase):
    def bump(self, objects, sha=SHA, date="2026-12-02T23:07:52Z", minimum="26.6\n"):
        def api(args, **kwargs):
            if args[-1] == "repos/muhmi/c64tools/commits/" + SHA:
                return json.dumps({"commit": {"committer": {"date": date}}})
            if args[-1] == "repos/muhmi/c64tools/contents/.macos-deployment-target?ref=" + SHA and minimum is not None:
                return minimum
            raise subprocess.CalledProcessError(1, args, output='{"message":"Not Found","status":"404"}')

        def fetch(url):
            if url not in objects:
                raise SystemExit(f"bump: cannot fetch {url}: HTTP Error 404")
            return objects[url]

        root = Path(__file__).resolve().parents[1]
        with tempfile.TemporaryDirectory() as temporary:
            formula = Path(temporary) / "c64dev.rb"
            self.original = (root / "Formula/c64dev.rb").read_text()
            formula.write_text(self.original)
            docs = [Path(temporary) / doc.name for doc in bump.DOC_PATHS]
            self.original_docs = [doc.read_text() for doc in bump.DOC_PATHS]
            for doc, text in zip(docs, self.original_docs):
                doc.write_text(text)
            with patch.object(bump, "FORMULA_PATH", formula), patch.object(bump, "DOC_PATHS", docs), \
                    patch.object(bump.subprocess, "check_output", side_effect=api), \
                    patch.object(bump, "fetch", side_effect=fetch):
                try:
                    bump.bump(sha)
                finally:
                    self.result = formula.read_text()
                    self.docs = [doc.read_text() for doc in docs]

    def published(self, bottle_bytes=BOTTLE, sums=SUMS):
        return {BASE + "/SHA256SUMS": sums, f"{BASE}/c64dev-{VERSION}.arm64_tahoe.bottle.tar.gz": bottle_bytes}

    def test_bump_points_url_version_and_bottle_at_the_release(self):
        self.bump(self.published())
        self.assertIn(f'url "{BASE}/c64dev-aarch64-macos"', self.result)
        self.assertIn(f'version "{VERSION}"', self.result)
        self.assertIn(f'sha256 "{DIGEST}"', self.result)
        self.assertIn(f'root_url "{BASE}"', self.result)
        self.assertIn('sha256 cellar: :any_skip_relocation, arm64_tahoe: "'
                      + hashlib.sha256(BOTTLE).hexdigest() + '"', self.result)

    def test_bump_writes_the_release_macos_minimum_into_every_doc(self):
        self.bump(self.published(), minimum="26.6\n")
        for original, doc in zip(self.original_docs, self.docs):
            self.assertIn("<!-- macos-minimum -->26.6<!-- /macos-minimum -->", doc)
            self.assertEqual(doc.count("<!-- macos-minimum -->"), original.count("<!-- macos-minimum -->"))
            self.assertNotIn("26.5", doc)

    def test_unreadable_macos_minimum_names_the_sha(self):
        with self.assertRaisesRegex(SystemExit, f"cannot read .macos-deployment-target at {SHA}"):
            self.bump(self.published(), minimum=None)
        self.assertEqual(self.result, self.original)
        self.assertEqual(self.docs, self.original_docs)

    def test_macos_minimum_must_be_a_version(self):
        with self.assertRaisesRegex(SystemExit, "is not a macOS version"):
            self.bump(self.published(), minimum="tahoe\n")
        self.assertEqual(self.result, self.original)
        self.assertEqual(self.docs, self.original_docs)

    def test_missing_commit_names_the_sha(self):
        with self.assertRaisesRegex(SystemExit, "cannot read commit 0{40}: .*Not Found"):
            self.bump({}, sha="0" * 40)
        self.assertEqual(self.result, self.original)

    def test_missing_bottle_names_the_object(self):
        objects = self.published()
        del objects[f"{BASE}/c64dev-{VERSION}.arm64_tahoe.bottle.tar.gz"]
        with self.assertRaisesRegex(SystemExit, f"c64dev-{VERSION}.arm64_tahoe.bottle.tar.gz"):
            self.bump(objects)
        self.assertEqual(self.result, self.original)

    def test_bottle_binary_must_match_the_release_manifest(self):
        with self.assertRaisesRegex(SystemExit, "differs from SHA256SUMS"):
            self.bump(self.published(bottle_bytes=bottle(b"tampered")))
        self.assertEqual(self.result, self.original)

    def test_bottle_must_hold_the_derived_version(self):
        with self.assertRaisesRegex(SystemExit, "differs from SHA256SUMS"):
            self.bump(self.published(bottle_bytes=bottle(BINARY, version="20260101.000000")))
        self.assertEqual(self.result, self.original)

    def test_commit_time_must_be_utc(self):
        with self.assertRaisesRegex(SystemExit, "UTC committer time"):
            self.bump(self.published(), date="2026-12-03T00:07:52+01:00")
        self.assertEqual(self.result, self.original)

    def test_sha_must_be_a_full_commit(self):
        with self.assertRaisesRegex(SystemExit, "full lowercase commit sha"):
            self.bump({}, sha=SHA[:7])


if __name__ == "__main__":
    unittest.main()
