class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d34503e44ad03bc3c6bf426cbf7b555bd1d1a437/c64dev-aarch64-macos"
  version "20261223.025725"
  sha256 "d4391832687bc1897d3991d2321ce8d3bdddcc77cea7fafde63723bfd6557433"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d34503e44ad03bc3c6bf426cbf7b555bd1d1a437"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "fe6bb6902cf6ac0bcc9b06ad0828c9082219363f29167041cae5cd12d274c9b1"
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
