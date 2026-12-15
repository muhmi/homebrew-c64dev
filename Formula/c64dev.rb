class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/303adbb70fc78837ad958d0ac571a9ce8eeef548/c64dev-aarch64-macos"
  version "20261215.132655"
  sha256 "0ea6ea307517af7d501b57c041d62836c5d3f68391d17d397b6804ddaafef041"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/303adbb70fc78837ad958d0ac571a9ce8eeef548"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "de3ce416d697373280af0f16f187c2ec2b8f96c58ca5d8099f07bf690e384f65"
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
