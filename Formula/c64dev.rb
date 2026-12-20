class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/ecf96bd80b2dbc5e37904880dd7d683cc1beb092/c64dev-aarch64-macos"
  version "20261220.144515"
  sha256 "a8cc9eafcdb9f01c2ba1be920cd2827927638fa6841f46173d2bbb1632c28c97"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/ecf96bd80b2dbc5e37904880dd7d683cc1beb092"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "749e09adad86f8ce9ae21d8c4184a94bf5a36637fe75a005dbbcf4d1d2ca6c14"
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
