class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/08771bab170dcd23b2caa2bc5a0bcaca193e651d/c64dev-aarch64-macos"
  version "20261225.014314"
  sha256 "6fad85bd97cb4f9c4707c65bec36623c0e033297379c8b4021e48f6495829604"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/08771bab170dcd23b2caa2bc5a0bcaca193e651d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9baacba346810f24fe3a2831bc41eb8a457c18d473fca209cab6f1a70be0e5b7"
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
