class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/57050caa0a98e10f118428b65ca0c6ade218c01f/c64dev-aarch64-macos"
  version "20261222.142243"
  sha256 "bf408b957138092ea7e4c62f986f42216c99222b0c38f2522e883fb93dbd8127"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/57050caa0a98e10f118428b65ca0c6ade218c01f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "a92b40dcc1932248e691951aa488347c30c0c7c21eb7d57a47d29620f5c068db"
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
