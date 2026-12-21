class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b55d205463578c303c75dfd412015c5317f34b56/c64dev-aarch64-macos"
  version "20261220.233401"
  sha256 "b8a01964c8f45123cb8d86b2272ed67f3dfb3ba9a53897df065aa2baa3e45f73"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/b55d205463578c303c75dfd412015c5317f34b56"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "7caf11df061671e8426cc67bd8cab3f6cf69790563b8d31d434de6cd63f163f2"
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
