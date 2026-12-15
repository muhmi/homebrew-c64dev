class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/ded11e15b8e5cfe0480f8424d71dfc1dc9faa6b6/c64dev-aarch64-macos"
  version "20261215.213811"
  sha256 "a8c76487f7362e3abea1f44ec0375a9c21ac755bc4ed2afded306ed017acef3d"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/ded11e15b8e5cfe0480f8424d71dfc1dc9faa6b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "1db817f0d81672bf23ffd90522f30a68413c4e77403cc08bcd3e01d597ce68c2"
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
