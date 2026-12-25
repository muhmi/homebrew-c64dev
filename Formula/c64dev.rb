class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/cddc6705c663c3474a620c596095f94ab61866b5/c64dev-aarch64-macos"
  version "20261225.151402"
  sha256 "9e770f13746a90f034298842d3a0b0e1e5ba79b0b380c534fbb68561bada72d8"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/cddc6705c663c3474a620c596095f94ab61866b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "3ced362c9626151bc20016e64f37a399481e00a5d2ed36c86cda70eb996bdb73"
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
