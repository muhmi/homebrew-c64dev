class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/cb6c924f9baf74fce69d927ae681a45875c63afc/c64dev-aarch64-macos"
  version "20261221.041111"
  sha256 "3af5ac7193c86da8abb3e471805f0df32e43990a7280ae299e91d6da58ce150e"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/cb6c924f9baf74fce69d927ae681a45875c63afc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "d5843d28861bcde641a1ecbc5489b8e6aee6de999c212aff9674944033d4e828"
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
