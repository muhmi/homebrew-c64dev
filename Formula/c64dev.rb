class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/06679ee8ca63ea64514f1671611da29eb643b976/c64dev-aarch64-macos"
  version "20261217.223839"
  sha256 "e5be1501d79c1fce5b4a590e821adc9b1bdcf884c0fb46f2ffab74c542dc07eb"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/06679ee8ca63ea64514f1671611da29eb643b976"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "eb3bb48ee8ff0b80b19cc3d08d5c5fb0b562b2d2adcd8e08cfdb39895245896d"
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
