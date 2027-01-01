class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/77ca74fbd2cf46dd93d2c2d5b348994505ae32ae/c64dev-aarch64-macos"
  version "20270101.082721"
  sha256 "9ceb7ed9e4190b9fcad4640a6afe661265528929d6804bc6842c492531b440e0"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/77ca74fbd2cf46dd93d2c2d5b348994505ae32ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9d5376cb3940b8ad41ad1434d10a19480efdc78ee2eff356836b44075e1c2644"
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
