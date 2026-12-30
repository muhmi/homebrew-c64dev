class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/5d5999683d36b62a0d4c7aae06a3fa24f86d9c36/c64dev-aarch64-macos"
  version "20261230.080421"
  sha256 "1822c3ad91769b552d7d70ebbd65162a9cfd0ee96017a51bd9686019c0f04af6"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/5d5999683d36b62a0d4c7aae06a3fa24f86d9c36"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "d8cf498a2992de6c85c4d574240a2bc3a9c24a4a466bf0f0baab92a3f232bed4"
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
