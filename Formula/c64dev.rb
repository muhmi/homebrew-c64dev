class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/dd62c2232a1e417b9053e99eb3a1eacf826c5060/c64dev-aarch64-macos"
  version "20261225.035303"
  sha256 "e30d8c984c08aee2d9c121c48f3b94f7e8de9bd610ffa7660c80570e7e503ec6"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/dd62c2232a1e417b9053e99eb3a1eacf826c5060"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9ab5a44f426eace616fc1c738d0fae953ede40cf5215bed40b9b336208e4f8a5"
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
