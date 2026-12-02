import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile

FORMULA_PATH = Path(__file__).resolve().parents[1] / "Formula/c64dev.rb"


def main():
    release = json.loads(subprocess.check_output(
        ["gh", "api", "repos/muhmi/c64tools/releases/latest"], text=True))
    pattern = re.compile(r"c64dev-[0-9a-f]+-(?:aarch64-macos|darwin-arm64)\.tar\.gz")
    asset, = [asset for asset in release["assets"] if pattern.fullmatch(asset["name"])]
    with tempfile.TemporaryDirectory() as temporary:
        archive = Path(temporary) / asset["name"]
        subprocess.run(["gh", "release", "download", release["tag_name"], "--repo", "muhmi/c64tools",
                        "--pattern", asset["name"],
                        "--output", str(archive)], check=True)
        with archive.open("rb") as stream:
            checksum = hashlib.sha256()
            for block in iter(lambda: stream.read(1024 * 1024), b""):
                checksum.update(block)
            digest = checksum.hexdigest()
        if asset["digest"] != "sha256:" + digest:
            raise ValueError("downloaded asset digest differs from GitHub metadata")
    version = release["published_at"].replace("-", "").replace(":", "").replace("T", ".").rstrip("Z")
    path = FORMULA_PATH
    formula = path.read_text()
    url = asset["browser_download_url"]
    for field, value in (("url", url), ("version", version), ("sha256", digest)):
        formula, count = re.subn(rf'^  {field} "[^"]+"', f'  {field} "{value}"', formula, flags=re.M)
        if count != 1:
            raise ValueError(f"expected one {field} stanza")
    path.write_text(formula)
    print(release["tag_name"])


if __name__ == "__main__":
    main()
