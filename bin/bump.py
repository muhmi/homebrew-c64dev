import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile


def main():
    releases = json.loads(subprocess.check_output(
        ["gh", "api", "repos/muhmi/c64tools/releases?per_page=100"], text=True))
    pattern = re.compile(r"c64dev-[0-9a-f]+-(?:aarch64-macos|darwin-arm64)\.tar\.gz")
    release = next(item for item in sorted(releases, key=lambda item: item["published_at"] or "", reverse=True)
                   if not item["draft"] and any(
        pattern.fullmatch(asset["name"]) for asset in item["assets"]))
    asset, = [asset for asset in release["assets"] if pattern.fullmatch(asset["name"])]
    with tempfile.TemporaryDirectory() as temporary:
        archive = Path(temporary) / asset["name"]
        subprocess.run(["gh", "release", "download", release["tag_name"], "--repo", "muhmi/c64tools",
                        "--pattern", asset["name"],
                        "--output", str(archive)], check=True)
        with archive.open("rb") as stream:
            digest = hashlib.file_digest(stream, "sha256").hexdigest()
    version = release["published_at"].replace("-", "").replace(":", "").replace("T", ".").rstrip("Z")
    path = Path(__file__).resolve().parents[1] / "Formula/c64dev.rb"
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
