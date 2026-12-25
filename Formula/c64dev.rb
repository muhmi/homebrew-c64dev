class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/e63cbbbfe8a2c626108ec1b26df0b7fa9a1c583d/c64dev-aarch64-macos"
  version "20261225.165715"
  sha256 "83611115dc027eeb70d99d032ca817922ced60a9439d9523298075daf4d3680d"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/e63cbbbfe8a2c626108ec1b26df0b7fa9a1c583d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "c1030660c0b8ce0bbac7ddc94323ab2be406a6e87197557ef3bfa35388e00cbb"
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
