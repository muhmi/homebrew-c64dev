class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/64c05b60b29b5ca098cf10fa038387ed8dcd140c/c64dev-aarch64-macos"
  version "20261230.124041"
  sha256 "c04031e374e724c1348acdc19a3c9503d6f1466de8614c5a22a6edb3e0a66986"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/64c05b60b29b5ca098cf10fa038387ed8dcd140c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "defda1d9432663513eb9750b06b9b995c7571c030dda01dbb1503e1fdeccce72"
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
