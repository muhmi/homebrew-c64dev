class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/5aa0d8d01a18c24d630f89a94e04e1036515378e/c64dev-aarch64-macos"
  version "20261224.012836"
  sha256 "9c52a85b860da6d60de4bf01edc2a51712b86309bd9cc2368834b5d0a974d26e"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/5aa0d8d01a18c24d630f89a94e04e1036515378e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "0b0570b6afb5181f659005a25bcf394d77ba486d2ef64b27e44c2069cc8d75f0"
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
