class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/a8360f346c1094734ad518150d1bf43e0c909bef/c64dev-aarch64-macos"
  version "20261215.103519"
  sha256 "ad1b25ca286d59d7c5876fe28118a7a2105164d412be7923efce91b63ab30079"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/a8360f346c1094734ad518150d1bf43e0c909bef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "c498dd2010037e452bb233f40f25888371b8a98988966dfd77ce9eeae97ff536"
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
