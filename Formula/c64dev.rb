class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/1c43da5cab3b7f3001a25f7894ac1ba8f2438387/c64dev-aarch64-macos"
  version "20261225.180615"
  sha256 "c8ec2c609c8af7935d9104b516604322040e605641a6671f3ef340e58e52d0b5"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/1c43da5cab3b7f3001a25f7894ac1ba8f2438387"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "b65aaaa1ddb18d58013adbd2b3d0f81f81ead5bc56d9f1e698605fdbec29012b"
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
