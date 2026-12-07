class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/daa0e85ed3c3e1821a1bc7b5118d2ea4f122039b/c64dev-aarch64-macos"
  version "20261207.172942"
  sha256 "b435583a48375eb554a29f74d28f0200b3d407bbf57080c67455181bbacef363"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/daa0e85ed3c3e1821a1bc7b5118d2ea4f122039b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "d250d384e758c4ce8471599ea9d392d2a64207b6305bfcfbfa738ffe9399a4b1"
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
