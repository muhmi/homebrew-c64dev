class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d9639d626d634622915f6985c71412aa774c0def/c64dev-aarch64-macos"
  version "20261216.150908"
  sha256 "a99095753eed1fb29b5d9831462f541fe38fbce1c7b958bdfa4a010d5602d15b"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d9639d626d634622915f6985c71412aa774c0def"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "4cdcc22cae3d6785913c29bad1769e5c256090dc2ff76ca3541f82489e99dafe"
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
