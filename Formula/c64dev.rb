class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/8b372e0aa7258fd9aa197504436f2c8dfee50797/c64dev-aarch64-macos"
  version "20270102.023846"
  sha256 "736f97068efba7312a3141602e2c4ece7310ab125dcf4a0573c0b0cb96ab18ac"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/8b372e0aa7258fd9aa197504436f2c8dfee50797"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "ce2376b9e6269fc1c87fb9b8c723547cee0169c32ef536484ece185dd01f021a"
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
