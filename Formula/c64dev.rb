class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/bf08721abb0dfa7eb9eed585b476790af36ca8b2/c64dev-aarch64-macos"
  version "20261225.192726"
  sha256 "321b1b4ad00e9fbf7b7b4bf9c4f4bdd21422367d98d23b3b50bec55e2e3b45bf"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/bf08721abb0dfa7eb9eed585b476790af36ca8b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "843fbcf9ea60372e9d5cf9ff5171f7c5c045380c7c6da4974e857be2154df8c1"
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
