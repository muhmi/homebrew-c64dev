class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/79e1f1cc4772f0ea21f2be87edfac485a4de533b/c64dev-aarch64-macos"
  version "20261224.002504"
  sha256 "a818eda27b8cf6a72ed21b627fc7ab1725531e8f9c64cd58539da737ecd93573"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/79e1f1cc4772f0ea21f2be87edfac485a4de533b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "15e4a43c9a5a454d609a1df0373f2e3f9cc9806ca922ca1d8b84beaec641f3bd"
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
