class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b8e769398d6b05f7fbb59881d30a7742512ebc0b/c64dev-aarch64-macos"
  version "20261231.172234"
  sha256 "bb7fb864d3e1d8c5d24a4f939fb58599eef28da302327b3309e9c2e0628497dc"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b8e769398d6b05f7fbb59881d30a7742512ebc0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "95e6e94c159c0bea9905f23d2a747a68988759ceda173e45b011c9e471094321"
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
