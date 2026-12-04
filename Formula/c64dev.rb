class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/2c1a4c8fc1ac968e87b54e105267867efbf795d2/c64dev-aarch64-macos"
  version "20261204.051715"
  sha256 "e62d1e90c969a51c46da3bda5187ff71f25a4eb671d905d74271c2e84157d1d8"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/2c1a4c8fc1ac968e87b54e105267867efbf795d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "469080839f5ba09e20ae97c2b4b31971bbe1beb02692cfd7f4ced8d1bc021dfa"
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
