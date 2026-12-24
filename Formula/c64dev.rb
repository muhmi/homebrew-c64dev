class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/db9b24502386b3442cebc7f72c92cafc1377936d/c64dev-aarch64-macos"
  version "20261224.063025"
  sha256 "98495ddbf18320de48b7d77b4b8851af0cbcf938d1eaa94f2683655f091ca011"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/db9b24502386b3442cebc7f72c92cafc1377936d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "a73d5bb84abaa9bda82313b8ac6a0c0faaf538c59ba397888e16f04f336aff0c"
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
