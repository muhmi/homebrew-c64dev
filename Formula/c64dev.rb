class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/f5618f22a3ec91c9245bf8fcd194dc16a5f6b4f8/c64dev-aarch64-macos"
  version "20261221.191828"
  sha256 "58b6edc9414b8ce39344924c48025d8211a181cbbbadfa2007ee470504250138"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/f5618f22a3ec91c9245bf8fcd194dc16a5f6b4f8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "e506f0920c1af3e03e78d3a14b999228621c45523437ad38da5ec4df10d8afe2"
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
