class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/2e1b4cbf11b86f4fde0d7b2908e1396fe683f031/c64dev-aarch64-macos"
  version "20261222.212724"
  sha256 "d0f42f30cede33a16d79be2919b5b2fb2e417f905c21f46f9658a14ccaf744ef"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/2e1b4cbf11b86f4fde0d7b2908e1396fe683f031"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "f0f66161b5e4bcd595dcbc17a3f9a927c3e7097312017725db47dfa161bb9878"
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
