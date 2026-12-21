class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/a0a2eaad3e29860243649df77bf9d76d02b2bce7/c64dev-aarch64-macos"
  version "20261221.111903"
  sha256 "3922e21643aaafd45eb8e8f016aba2d7767e83f472b0c04ad81d5012114c16c4"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/a0a2eaad3e29860243649df77bf9d76d02b2bce7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9c2c448fe698341684e675eb7677395a8a986a59093ec86d5bb2c8a724e5ba43"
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
