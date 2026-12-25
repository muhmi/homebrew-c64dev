class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/04f263c889b9c8a4305724b9d8a984c938c941b7/c64dev-aarch64-macos"
  version "20261225.191728"
  sha256 "035691fa9915e86f983cf281f21afa95c055c130a9aa74d24146138532ad206f"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/04f263c889b9c8a4305724b9d8a984c938c941b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "16a0f7ea536b74a13e1830e63f05a702bdfdd1001e28ca31221b3b05c95a5ce4"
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
