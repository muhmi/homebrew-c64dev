class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/644ae58680f023801389269a6f2916bcebe70718/c64dev-aarch64-macos"
  version "20261218.233658"
  sha256 "fd064aa91916ba1c7e01d599b440e9681dc950d15bff552a28bf95f95a60bf84"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/644ae58680f023801389269a6f2916bcebe70718"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "4532ae0822b4a15fbf209447e1735a9829bc7264cbd1869de9bc3497fbc74534"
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
