class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/fafa5ea60bc406cc9ffaaff04cd904614c7bf323/c64dev-aarch64-macos"
  version "20261223.213154"
  sha256 "460e52aecd252664569a1d72c5f1893ab599abb58b7afb3bfcf2048b0019e64e"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/fafa5ea60bc406cc9ffaaff04cd904614c7bf323"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "d4b610a8e5fe17496ea31b76551b88fdbc4fe6ee55421b0497d3bab9559b57f2"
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
