class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/7f5924aece411712a31c2e706a7163e06f483d59/c64dev-aarch64-macos"
  version "20261212.230420"
  sha256 "ad9fc160963a083d5d24372b3771248b4a5c324e748f0a4aa888eeb48014372f"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/7f5924aece411712a31c2e706a7163e06f483d59"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "3eee33ffecd5aa2ecadf96e6f46f62ffd2f844c8b7d61b259933fb1366ba0e7c"
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  def install
    libexec.install "c64dev-aarch64-macos" => "c64dev"
    bin.install_symlink libexec/"c64dev"
  end

  test do
    (testpath/"proof.asm").write "* = $1000\nlda #6\nrts\n"
    system bin/"c64dev", "asm", "proof.asm", "-o", "proof.prg"
    assert_equal [0x00, 0x10, 0xa9, 0x06, 0x60], (testpath/"proof.prg").binread.bytes
    system "/usr/bin/codesign", "--verify", "--strict", libexec/"c64dev"
    refute_match "com.apple.quarantine", shell_output("/usr/bin/xattr -lr #{libexec}")
  end
end
