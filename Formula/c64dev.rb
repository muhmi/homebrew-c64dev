class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/e80bfb2089886e307e5c9661003d2681c284f11e/c64dev-aarch64-macos"
  version "20261214.202109"
  sha256 "1e71c8de7cc696e6e5c98696ad8877c3217749bfec58c1bbf2f8eac1c9add424"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/e80bfb2089886e307e5c9661003d2681c284f11e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "8a3ba5630dfd0620217ee5364b6e15d3303dcc46b5d01ee54ca3f8e288c506f4"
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
