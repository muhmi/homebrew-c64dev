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
    def bump(self, objects, sha=SHA, date="2026-12-02T23:07:52Z"):
        def commit(args, **kwargs):
            if args[-1] != "repos/muhmi/c64tools/commits/" + SHA:
                raise subprocess.CalledProcessError(1, args, output='{"message":"Not Found","status":"404"}')
            return json.dumps({"commit": {"committer": {"date": date}}})

        def fetch(url):
            if url not in objects:
                raise SystemExit(f"bump: cannot fetch {url}: HTTP Error 404")
            return objects[url]

        with tempfile.TemporaryDirectory() as temporary:
            formula = Path(temporary) / "c64dev.rb"
            self.original = (Path(__file__).resolve().parents[1] / "Formula/c64dev.rb").read_text()
            formula.write_text(self.original)
            docs = []
            for name in ("README.md", "docs/artists.md"):
                document = Path(temporary) / Path(name).name
                document.write_text((Path(__file__).resolve().parents[1] / name).read_text())
                docs.append(document)
            with patch.object(bump, "FORMULA_PATH", formula), \
                    patch.object(bump, "DOC_PATHS", docs), \
                    patch.object(bump.subprocess, "check_output", side_effect=commit), \
                    patch.object(bump, "fetch", side_effect=fetch):
                try:
                    bump.bump(sha)
                finally:
                    self.result = formula.read_text()
                    self.docs = [document.read_text() for document in docs]

    def published(self, bottle_bytes=BOTTLE, sums=SUMS, macos="tahoe", minimum="26.5.1"):
        return {BASE + "/SHA256SUMS": sums, f"{BASE}/c64dev-{VERSION}.arm64_{macos}.bottle.tar.gz": bottle_bytes,
                BASE + "/release-metadata.json": json.dumps({"macos_release": macos, "macos_minimum": minimum}).encode()}

    def test_bump_points_url_version_and_bottle_at_the_release(self):
        self.bump(self.published())
        self.assertIn(f'url "{BASE}/c64dev-aarch64-macos"', self.result)
        self.assertIn(f'version "{VERSION}"', self.result)
        self.assertIn(f'sha256 "{DIGEST}"', self.result)
        self.assertIn(f'root_url "{BASE}"', self.result)
        self.assertIn('MINIMUM = "26.5.1".freeze', self.result)
        self.assertIn('sha256 cellar: :any_skip_relocation, arm64_tahoe: "'
                       + hashlib.sha256(BOTTLE).hexdigest() + '"', self.result)

    def test_alternate_major_updates_bottle_tag_and_minimum_together(self):
        self.bump(self.published(macos="sequoia", minimum="15.7.1"))
        self.assertIn('sha256 cellar: :any_skip_relocation, arm64_sequoia: "'
                      + hashlib.sha256(BOTTLE).hexdigest() + '"', self.result)
        self.assertIn('depends_on macos: :sequoia', self.result)
        self.assertIn('MINIMUM = "15.7.1".freeze', self.result)
        self.assertNotIn('tahoe', self.result)
        for document in self.docs:
            self.assertIn('<!-- macos-minimum -->15.7.1<!-- /macos-minimum -->', document)
            self.assertNotIn('26.5.1', document)
            self.assertNotIn('Tahoe', document)

    def test_docs_check_detects_drift_in_each_document(self):
        for name in ("README.md", "artists.md"):
            with self.subTest(document=name), tempfile.TemporaryDirectory() as temporary:
                formula = Path(temporary) / "c64dev.rb"
                formula.write_text('  MINIMUM = "15.7.1".freeze\n')
                docs = [Path(temporary) / filename for filename in ("README.md", "artists.md")]
                for document in docs:
                    document.write_text('macOS <!-- macos-minimum -->15.7.1<!-- /macos-minimum --> or newer')
                with patch.object(bump, "FORMULA_PATH", formula), patch.object(bump, "DOC_PATHS", docs):
                    bump.check_docs()
                    stale = Path(temporary) / name
                    stale.write_text(stale.read_text().replace('15.7.1', '26.5.1'))
                    with self.assertRaisesRegex(SystemExit, name + '.*15.7.1'):
                        bump.check_docs()

    def test_doc_markers_must_be_unique_and_paired(self):
        marker = '<!-- macos-minimum -->15.7.1<!-- /macos-minimum -->'
        for text in ('macOS 15.7.1', marker * 2, marker + '<!-- macos-minimum -->',
                     '<!-- /macos-minimum --><!-- macos-minimum -->'):
            with self.subTest(text=text), self.assertRaisesRegex(SystemExit, 'README.md'):
                bump.rewrite_doc(Path('README.md'), text, '26.5.1')

    def test_missing_metadata_refuses_before_writing(self):
        objects = self.published()
        del objects[BASE + "/release-metadata.json"]
        with self.assertRaisesRegex(SystemExit, "release-metadata.json"):
            self.bump(objects)
        self.assertEqual(self.result, self.original)

    def test_invalid_full_minimum_refuses_before_writing(self):
        for minimum in (None, 26, "26", "26.5", "26.5.1\n", "26.5.1\"", "26.5.1.0"):
            with self.subTest(minimum=minimum):
                with self.assertRaisesRegex(SystemExit, "release metadata"):
                    self.bump(self.published(minimum=minimum))
                self.assertEqual(self.result, self.original)

    def test_malformed_metadata_refuses_before_writing(self):
        for data in (b"not json", b"[]", b"{}", b'{"macos_release": "tahoe"}',
                     b'{"macos_release": 26, "macos_minimum": "26.5.1"}',
                     b'{"macos_release": "../tahoe", "macos_minimum": "26.5.1"}',
                     b'{"macos_release": "tahoe", "macos_minimum": "26.5.1", "extra": 1}',
                     b'{"macos_release": "sequoia", "macos_release": "tahoe", "macos_minimum": "26.5.1"}'):
            with self.subTest(data=data):
                objects = self.published()
                objects[BASE + "/release-metadata.json"] = data
                with self.assertRaisesRegex(SystemExit, "release metadata"):
                    self.bump(objects)
                self.assertEqual(self.result, self.original)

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
