class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/019d5e8a37f5bb0c8efed64fda24372fead79b4f/c64dev-aarch64-macos"
  version "20261215.204719"
  sha256 "5fe51655ef1446821d5ff67c5cd7b99c95eaff2e44d110728b7570134c18f3fc"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/019d5e8a37f5bb0c8efed64fda24372fead79b4f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "7e25a62baba04d34f586e8b08a3b3580ecab96c10e3be449afb412ddb526b268"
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
