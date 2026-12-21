class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/669a3bbc993e3c252bae6c2f4b0ba5c806719ad2/c64dev-aarch64-macos"
  version "20261221.133443"
  sha256 "5ff6acfb298293bb650ebe5f736ce104295751b6626a63ba0575eaf4898df628"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/669a3bbc993e3c252bae6c2f4b0ba5c806719ad2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9fffdef7a101f7b9c731e658cce70832af95b067d0d0026e5cf4f25cf9b098e8"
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
