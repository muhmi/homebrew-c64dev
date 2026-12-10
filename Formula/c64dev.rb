class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/c89974744e4a9769867a9912a9436710a4387bca/c64dev-aarch64-macos"
  version "20261210.035235"
  sha256 "29bd3e13ae2fcd1c16614149798d166dd38a6ab3fb66dd3ca52ad996aae4f72d"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/c89974744e4a9769867a9912a9436710a4387bca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "27d4d76dcf3547e7d2de558f82151bc260db0800b6723fd6d7414e29ab523024"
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
