class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b6d138bdbbaccd45b4e07f00e3731d3cb8b49646/c64dev-aarch64-macos"
  version "20261222.203243"
  sha256 "3f80346333299ab2263a518d574523c6f9edc5e850a80a969014af3fe7e76575"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b6d138bdbbaccd45b4e07f00e3731d3cb8b49646"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "26f12efb64c5a516d85eab768f63d25202e783ec37711e5e004b6a8559645254"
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
