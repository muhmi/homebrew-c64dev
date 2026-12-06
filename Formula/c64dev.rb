class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/10ed3f04ac25367ea1a33626c8c2c0ae6369c600/c64dev-aarch64-macos"
  version "20261206.004717"
  sha256 "865544fa74c53fab1020e4b889125812ecea2a3ba6a5f62da6f7ee4db9e5c9b8"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/10ed3f04ac25367ea1a33626c8c2c0ae6369c600"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "5518133d87033c0965a9cf224bcfa9c6d1b5f83cb402123c866244d4dcc82d8c"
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
