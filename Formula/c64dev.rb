class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/bac9f759e4822a9720f71d8298352c3829749dcd/c64dev-aarch64-macos"
  version "20261224.112623"
  sha256 "b4f77030c3cd4686befd6d522a44eb03769b7e1e6b98b0593e7e04ee24fd2918"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/bac9f759e4822a9720f71d8298352c3829749dcd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "6ceadcab2b81fb2d8e2bb971c05d0be9e9b30dc06a1274da2ba3b6f0755f0a8c"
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
