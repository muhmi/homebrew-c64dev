class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/c9cd48f225a58ee04d28dfa62875db0e9f5c953e/c64dev-aarch64-macos"
  version "20261222.184321"
  sha256 "f5d19dc1344723f31aa96bd2c430b7d8779036e52793b3454691352e565d2824"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/c9cd48f225a58ee04d28dfa62875db0e9f5c953e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "101b33acd8b61aab0d6218768ec64e5b24a1b3fe4bc1f4933b0bd19d8289bc28"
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
