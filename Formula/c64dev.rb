class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/3dd067457763742a4285caa5ac0bbdc2abfbd179/c64dev-aarch64-macos"
  version "20261224.171930"
  sha256 "4aaa14853f9e040059fad08ef89a9f78bcaf30d1487d8c55449370021789f134"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/3dd067457763742a4285caa5ac0bbdc2abfbd179"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "b67eb222981b124139b310fd7588c058d9c5194aae6ec486ea4c6e9bd85438f6"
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
