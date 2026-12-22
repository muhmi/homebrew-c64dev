class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/739485749675ded069ba420a1617fa20cc76e086/c64dev-aarch64-macos"
  version "20261222.222759"
  sha256 "72f9b98164090eed44f60ff3405a94edbde7e414f43c352cd56dc3ee1552a884"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/739485749675ded069ba420a1617fa20cc76e086"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "7e5ffa96b1152b3cd27c488e9604ffb9dc93637ef07bd722af649d4e13f2d9f5"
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
