class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/6d67b277227de2a4cd2b96b3740e8813de14f9c7/c64dev-aarch64-macos"
  version "20261222.140752"
  sha256 "9a8c98e251a38b4c28173f49e852c941ba78b318c5f96317e18b9422c6cd53cf"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/6d67b277227de2a4cd2b96b3740e8813de14f9c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9a03d8622afd1b52b22398f6a310d5855e9c9eb912b4b3ab43bce1a679b5b815"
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
