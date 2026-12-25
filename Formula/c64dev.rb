class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/ab4acf42ec9c59c9d7416671d894c7425fd04a61/c64dev-aarch64-macos"
  version "20261225.003757"
  sha256 "3a9e628fe4507383d9a7097cfef3a8348f2c376d37951fe8eb14eafab3ac20a9"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/ab4acf42ec9c59c9d7416671d894c7425fd04a61"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "3c23d321af2f3d62ad74143347625fc1f59d8402fef37697edaaef7a608e0d43"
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
