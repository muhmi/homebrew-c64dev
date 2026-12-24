class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/299e5b73fc0d5b40fee5cb44c7903025339ab872/c64dev-aarch64-macos"
  version "20261224.204121"
  sha256 "6ac4b51aadf8f54d8454af6a444064e4cbeda95e4e93de176f64c6783a4a9ed1"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/299e5b73fc0d5b40fee5cb44c7903025339ab872"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "e1af92a48a2b8ed0da92a2895890c702ef37b11a2d5b0fd02af5281c18f38264"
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
