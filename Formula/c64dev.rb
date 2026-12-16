class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/8a8025c36c3b08669256d59faf7c9c45724ea27b/c64dev-aarch64-macos"
  version "20261216.224845"
  sha256 "b83d7d427867aacdd25d9ad80a01a1ba705ec41c6cdd665a228925b77ad30471"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/8a8025c36c3b08669256d59faf7c9c45724ea27b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "dbb44d41bc9e8fbd996850dfd07731a343d1bf71b890f217f082ba2dc36fa4f0"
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
