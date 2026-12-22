class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b268af56d32539550b9c2c2bb3ec8ddc9dba1987/c64dev-aarch64-macos"
  version "20261222.183342"
  sha256 "b5993d866a5e1fb63662750efcf3d42f35e7cb8e28c5d4719af448c08c8be36e"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b268af56d32539550b9c2c2bb3ec8ddc9dba1987"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "de99d30c454021b96c57888f73a1fdaa28363bc81f64e072ac555414d84a221f"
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
