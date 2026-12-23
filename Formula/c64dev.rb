class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/80d9ef9cd28005f1462362e6701af87d0ad34f3c/c64dev-aarch64-macos"
  version "20261222.232947"
  sha256 "d544e4475885515d4405f46948b202864248180cf2245517e591bd90867e81c1"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/80d9ef9cd28005f1462362e6701af87d0ad34f3c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "6764f6b05157505308490dd2786e535aa69cbeafc77c9b4fce72ef6192fa7232"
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
