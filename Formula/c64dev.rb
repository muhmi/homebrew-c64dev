class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/10169942706c2a264c75d1e16bc3827d330feb4b/c64dev-aarch64-macos"
  version "20261229.090557"
  sha256 "da7a3581a4bce2edf49ec86bcf0101e264a15f310885866e58c6910c23bc3677"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/10169942706c2a264c75d1e16bc3827d330feb4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "19f8a01b1c66b673869c61c1d7f4826487aa41cb5f553479bec6d052cf1d8637"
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
