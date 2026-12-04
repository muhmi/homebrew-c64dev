class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/95d18ba35f62c9871b992b3ce940736192026479/c64dev-aarch64-macos"
  version "20261204.065517"
  sha256 "865394ae1f2e069d41a6e369cb65c5f95da07dafd9f2c05744d4e5478810b28e"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/95d18ba35f62c9871b992b3ce940736192026479"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "f51ea93ba3d170440dbf96c47d15f6c82a41e1daf12481de2fa1d88f1fdd2444"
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
