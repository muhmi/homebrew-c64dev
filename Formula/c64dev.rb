class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/fee5b69d190c610acd10fd8145f442918badcd0d/c64dev-aarch64-macos"
  version "20261215.184329"
  sha256 "8049b038b12f660a6b95ca3cf87cb2615bb1adc0def4c1d807653883f9e87cd7"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/fee5b69d190c610acd10fd8145f442918badcd0d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "efad3fbbfeec5c1cadb1dd314a4629c1da756c3814ba3213ed52e42f1e066d62"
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
