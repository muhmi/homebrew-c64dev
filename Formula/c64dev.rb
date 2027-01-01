class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/9e4f25c5b23594cdd86acc7dcd1789e9e71741ce/c64dev-aarch64-macos"
  version "20270101.104526"
  sha256 "3395aa367fe0465ca94e64c0e0306b8e76bc0d53387d7145502944d9bd4f16d2"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/9e4f25c5b23594cdd86acc7dcd1789e9e71741ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "5a78a8b99a9cb52fb61ba7ddbe0a34aa139a2d959b254031473c8bb4763f3e0f"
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
