class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/71aa2fd34905ef642cb094051b0a7a912ec19ba3/c64dev-aarch64-macos"
  version "20261224.071332"
  sha256 "ad7e7318b7a0f1dba9441c58075037df33e6b81bdf637e6c787db58fa991d80b"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/71aa2fd34905ef642cb094051b0a7a912ec19ba3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "263df51ffa79e48579152aa5d9dd70ad1e29bcabefc9dd6d938a209bd59c8d84"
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
