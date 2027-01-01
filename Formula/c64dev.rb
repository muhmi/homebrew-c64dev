class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/78129320529978cbfd3217ca93d5077b8fe54435/c64dev-aarch64-macos"
  version "20270101.141334"
  sha256 "ca5471f5396e127f6737f56ee6e66905a4186cfe88ef0d0775decf48f4675452"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/78129320529978cbfd3217ca93d5077b8fe54435"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "809a2d603313c806776aad3fb88c24c2dfed3328034414c7d2c94ae5fbccf528"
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
