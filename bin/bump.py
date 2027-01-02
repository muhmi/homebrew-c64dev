import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import sys
import tarfile
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parents[1]
FORMULA_PATH = ROOT / "Formula/c64dev.rb"
DOC_PATHS = (ROOT / "README.md", ROOT / "docs/artists.md")
BUCKET = "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/"


def fetch(url):
    try:
        with urlopen(url, timeout=120) as response:
            return response.read()
    except OSError as error:
        raise SystemExit(f"bump: cannot fetch {url}: {error}") from error


def release_version(sha):
    try:
        commit = json.loads(subprocess.check_output(["gh", "api", "repos/muhmi/c64tools/commits/" + sha], text=True))
    except subprocess.CalledProcessError as error:
        raise SystemExit(f"bump: cannot read commit {sha}: {error.output}") from error
    date = commit["commit"]["committer"]["date"]
    # Must match c64tools bin/publish-release.py release_version, which names the bottle.
    stamp = re.fullmatch(r"(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)Z", date)
    if not stamp:
        raise SystemExit(f"bump: commit {sha} has no UTC committer time: {date!r}")
    return "".join(stamp.groups()[:3]) + "." + "".join(stamp.groups()[3:])


def release_metadata(base):
    def unique_fields(pairs):
        if len(dict(pairs)) != len(pairs):
            raise ValueError("duplicate field")
        return dict(pairs)

    try:
        metadata = json.loads(fetch(base + "/release-metadata.json"), object_pairs_hook=unique_fields)
    except ValueError as error:
        raise SystemExit(f"bump: invalid release metadata: {error}") from error
    if (not isinstance(metadata, dict) or set(metadata) != {"macos_release", "macos_minimum"} or
            not isinstance(metadata["macos_release"], str) or
            not re.fullmatch(r"[a-z]+(?:_[a-z]+)*", metadata["macos_release"]) or
            not isinstance(metadata["macos_minimum"], str) or
            not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", metadata["macos_minimum"])):
        raise SystemExit("bump: invalid release metadata: expected macos_release and full macos_minimum")
    return metadata


def rewrite_doc(path, text, minimum):
    start, end = "<!-- macos-minimum -->", "<!-- /macos-minimum -->"
    if text.count(start) != 1 or text.count(end) != 1 or text.index(start) > text.index(end):
        raise SystemExit(f"bump: expected one macos-minimum marker pair in {path}")
    before, rest = text.split(start)
    _, after = rest.split(end)
    return before + start + minimum + end + after


def check_docs():
    matches = re.findall(r'^  MINIMUM = "([0-9]+\.[0-9]+\.[0-9]+)"\.freeze$',
                         FORMULA_PATH.read_text(), flags=re.M)
    if len(matches) != 1:
        raise SystemExit(f"bump: expected one full MINIMUM in {FORMULA_PATH}")
    minimum = matches[0]
    for path in DOC_PATHS:
        text = path.read_text()
        if rewrite_doc(path, text, minimum) != text:
            raise SystemExit(f"bump: {path} minimum differs from formula MINIMUM {minimum}")
    print(f"docs minimum matches formula: macOS {minimum}")


def bump(sha):
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise SystemExit(f"bump: {sha!r} is not a full lowercase commit sha")
    version = release_version(sha)
    base = BUCKET + sha
    metadata = release_metadata(base)
    macos = metadata["macos_release"]
    tag = "arm64_" + macos
    sums = dict(reversed(line.split()) for line in fetch(base + "/SHA256SUMS").decode().splitlines())
    digest = sums["c64dev-aarch64-macos"]
    name = f"c64dev-{version}.{tag}.bottle.tar.gz"
    data = fetch(f"{base}/{name}")
    with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
        try:
            binary = archive.extractfile(f"c64dev/{version}/libexec/c64dev").read()
        except KeyError:
            binary = b""
    if hashlib.sha256(binary).hexdigest() != digest:
        raise SystemExit(f"bump: the binary in {name} differs from SHA256SUMS")
    formula = FORMULA_PATH.read_text()
    for pattern, value in ((r'^  url "[^"]+"', f'  url "{base}/c64dev-aarch64-macos"'),
                           (r'^  MINIMUM = "[^"]+"\.freeze$',
                            f'  MINIMUM = "{metadata["macos_minimum"]}".freeze'),
                           (r'^  version "[^"]+"', f'  version "{version}"'),
                           (r'^  sha256 "[^"]+"', f'  sha256 "{digest}"'),
                           (r'^    root_url "[^"]+"', f'    root_url "{base}"'),
                           (r'^    sha256 cellar: :any_skip_relocation, [a-z0-9_]+: "[^"]+"',
                            f'    sha256 cellar: :any_skip_relocation, {tag}: "{hashlib.sha256(data).hexdigest()}"'),
                           (r'^  depends_on macos: :[a-z_]+$',
                            f'  depends_on macos: :{macos}')):
        formula, count = re.subn(pattern, value, formula, flags=re.M)
        if count != 1:
            raise SystemExit(f"bump: expected one match of {pattern} in {FORMULA_PATH.name}")
    docs = [(path, rewrite_doc(path, path.read_text(), metadata["macos_minimum"])) for path in DOC_PATHS]
    FORMULA_PATH.write_text(formula)
    for path, text in docs:
        path.write_text(text)
    print(f"c64dev {version} at {sha}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: bump.py <c64tools commit sha> | --check-docs")
    if sys.argv[1] == "--check-docs":
        check_docs()
    else:
        bump(sys.argv[1])
