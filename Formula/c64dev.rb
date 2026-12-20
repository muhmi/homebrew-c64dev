class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d85e0e8eec5157435d0790e44cc97cf0b4249910/c64dev-aarch64-macos"
  version "20261220.041341"
  sha256 "c41d6aa35dd22b56a48e8b4bfb32c763649bb9f89595794c8099c4e08c786d93"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d85e0e8eec5157435d0790e44cc97cf0b4249910"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "922a4901e62f7e91bbca07ae3ee37773eff40bbe80b99fae59c6fd139e2de5dc"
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
