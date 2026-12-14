class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/9a7b40087906e25b285cbc95f38c60a0393c992b/c64dev-aarch64-macos"
  version "20261214.163339"
  sha256 "368f7f9d7c548ab4f94e49a5ba45543a76666f1b417b06ddb655e778f2fc4342"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/9a7b40087906e25b285cbc95f38c60a0393c992b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "5739623c0bf65576e769e2b675c262a34fdbeb13c0b921046d8375a5830a6cff"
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
