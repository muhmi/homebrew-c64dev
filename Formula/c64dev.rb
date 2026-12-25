class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/4623e75544921f8ee7d9818a9dcea21a47fa06d2/c64dev-aarch64-macos"
  version "20261225.211851"
  sha256 "0ed2ea7c099b0b0b054d54a7f5ba30f01b6e1646524df5be5d5eb81d5f8174fc"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/4623e75544921f8ee7d9818a9dcea21a47fa06d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "8b190071c4f41b7120828011b16768310d3ef3ed7c8a1f15b2c430adc05b2b02"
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
