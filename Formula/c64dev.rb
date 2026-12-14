class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/8850576f95b814da28a0df873dfa85ff726b0719/c64dev-aarch64-macos"
  version "20261214.144129"
  sha256 "0f5d38b324397293ff33738c5bffd64396d811442dde18c78e9fec4e0ae66784"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/8850576f95b814da28a0df873dfa85ff726b0719"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "50144c7b30b14f8460e3fc7735862795c1d7a7a41d010806a2c5546ad293ba53"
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
