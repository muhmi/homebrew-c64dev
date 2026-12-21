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
DOC_PATHS = [ROOT / "README.md", ROOT / "docs/artists.md"]
MINIMUM = re.compile(r"(<!-- macos-minimum -->)[^<]*(<!-- /macos-minimum -->)")
BUCKET = "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/"
TAG = "arm64_tahoe"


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


def macos_minimum(sha):
    try:
        text = subprocess.check_output(["gh", "api", "-H", "Accept: application/vnd.github.raw",
                                        "repos/muhmi/c64tools/contents/.macos-deployment-target?ref=" + sha], text=True)
    except subprocess.CalledProcessError as error:
        raise SystemExit(f"bump: cannot read .macos-deployment-target at {sha}: {error.output}") from error
    if not re.fullmatch(r"\d+(\.\d+){1,2}\n?", text):
        raise SystemExit(f"bump: .macos-deployment-target at {sha} is not a macOS version: {text!r}")
    return text.strip()


def bump(sha):
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise SystemExit(f"bump: {sha!r} is not a full lowercase commit sha")
    version = release_version(sha)
    base = BUCKET + sha
    sums = dict(reversed(line.split()) for line in fetch(base + "/SHA256SUMS").decode().splitlines())
    digest = sums["c64dev-aarch64-macos"]
    name = f"c64dev-{version}.{TAG}.bottle.tar.gz"
    data = fetch(f"{base}/{name}")
    with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
        try:
            binary = archive.extractfile(f"c64dev/{version}/libexec/c64dev").read()
        except KeyError:
            binary = b""
    if hashlib.sha256(binary).hexdigest() != digest:
        raise SystemExit(f"bump: the binary in {name} differs from SHA256SUMS")
    minimum = macos_minimum(sha)
    docs = {}
    for path in DOC_PATHS:
        text, count = MINIMUM.subn(rf"\g<1>{minimum}\g<2>", path.read_text())
        if count == 0:
            raise SystemExit(f"bump: no macos-minimum marker in {path.name}")
        docs[path] = text
    formula = FORMULA_PATH.read_text()
    for pattern, value in ((r'^  url "[^"]+"', f'  url "{base}/c64dev-aarch64-macos"'),
                           (r'^  version "[^"]+"', f'  version "{version}"'),
                           (r'^  sha256 "[^"]+"', f'  sha256 "{digest}"'),
                           (r'^    root_url "[^"]+"', f'    root_url "{base}"'),
                           (rf'^    sha256 cellar: :any_skip_relocation, {TAG}: "[^"]+"',
                            f'    sha256 cellar: :any_skip_relocation, {TAG}: "{hashlib.sha256(data).hexdigest()}"')):
        formula, count = re.subn(pattern, value, formula, flags=re.M)
        if count != 1:
            raise SystemExit(f"bump: expected one match of {pattern} in {FORMULA_PATH.name}")
    FORMULA_PATH.write_text(formula)
    for path, text in docs.items():
        path.write_text(text)
    print(f"c64dev {version} at {sha}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: bump.py <c64tools commit sha>")
    bump(sys.argv[1])
