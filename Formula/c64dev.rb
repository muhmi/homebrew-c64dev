class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/4da9a93d72e75f201d500693e53a83371d596a56/c64dev-aarch64-macos"
  version "20261208.230413"
  sha256 "2b18208807df9c9f057ad273102c984e7da4406f37737e09fbee463a8a8faa92"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/4da9a93d72e75f201d500693e53a83371d596a56"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "c9c7250b0f8ae09cbf54b5d91fccff4099c0b40e010bf1f5bec8b7b127c40fec"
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
