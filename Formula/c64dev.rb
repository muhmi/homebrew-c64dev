class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b275ad4b82b7aa87b84f6dcd4753f83367f8e125/c64dev-aarch64-macos"
  version "20261225.143959"
  sha256 "f810da3182a0ef051c250ce2e96bbd559762d667697d25ac7a098d0d8ca0def5"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b275ad4b82b7aa87b84f6dcd4753f83367f8e125"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "e54ddd36fde1d0c3616b85dae9937a5d7118a8999a7c5b63b51cb497c2603e4a"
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
