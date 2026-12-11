class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/21227d4d79ffcada768dd4f7e499bc668d43551f/c64dev-aarch64-macos"
  version "20261211.015145"
  sha256 "ecae157b8e544b705958c99069d2da9172ac32036b63c37fbca0c820ea1fa81b"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/21227d4d79ffcada768dd4f7e499bc668d43551f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "416cef2dbd7ac2ee1986b8d8a5abd815f41363a7d53c8ffffcce42cb10e75bdd"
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
