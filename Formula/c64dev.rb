class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/f36a5db564a55251fea31a438fa6b4a15a5a88ea/c64dev-aarch64-macos"
  version "20261224.180901"
  sha256 "e807f9a4c0f0240801ce9bff755ce3059ebe24bba2ca529a3792de08eb6a985a"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/f36a5db564a55251fea31a438fa6b4a15a5a88ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "d5f1defa032aeb6b9ebb0d77dddc5ba77c70d9e7f5d41c26a6f037371ce87aa6"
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
