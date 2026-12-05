class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/af278847374107f19154fefaec3d0d9298a45caa/c64dev-aarch64-macos"
  version "20261205.021442"
  sha256 "e709759a7fb85041176f0d5233ea88bdc3d2093d948b99dd3a5f6f690e76edf1"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/af278847374107f19154fefaec3d0d9298a45caa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "79cd68a578ca5082246fbdf0428b1e0bb0070ac9c57b45b82182927da902d3ed"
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
