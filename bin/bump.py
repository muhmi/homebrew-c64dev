import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile

FORMULA_PATH = Path(__file__).resolve().parents[1] / "Formula/c64dev.rb"


def bump(sha):
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise SystemExit(f"bump: {sha!r} is not a full lowercase commit sha")
    tag = "c64dev-" + sha
    try:
        release = json.loads(subprocess.check_output(
            ["gh", "api", "repos/muhmi/c64tools/releases/tags/" + tag], text=True))
    except subprocess.CalledProcessError as error:
        raise SystemExit(f"bump: cannot read release {tag}: {error.output}") from error
    name = f"c64dev-{sha}-aarch64-macos.tar.gz"
    assets = [asset for asset in release["assets"] if asset["name"] == name]
    if not assets:
        raise SystemExit(f"bump: release {tag} has no asset {name}")
    asset = assets[0]
    with tempfile.TemporaryDirectory() as temporary:
        archive = Path(temporary) / name
        subprocess.run(["gh", "release", "download", tag, "--repo", "muhmi/c64tools",
                        "--pattern", name, "--output", str(archive)], check=True)
        digest = hashlib.sha256(archive.read_bytes()).hexdigest()
        if asset["digest"] != "sha256:" + digest:
            raise SystemExit(f"bump: downloaded {name} digest differs from GitHub metadata")
    version = release["published_at"].replace("-", "").replace(":", "").replace("T", ".").rstrip("Z")
    formula = FORMULA_PATH.read_text()
    for field, value in (("url", asset["browser_download_url"]), ("version", version), ("sha256", digest)):
        formula, count = re.subn(rf'^  {field} "[^"]+"', f'  {field} "{value}"', formula, flags=re.M)
        if count != 1:
            raise SystemExit(f"bump: expected one {field} stanza in {FORMULA_PATH.name}")
    FORMULA_PATH.write_text(formula)
    print(tag)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: bump.py <c64tools commit sha>")
    bump(sys.argv[1])
