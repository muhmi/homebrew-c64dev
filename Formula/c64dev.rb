class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/bf6e0c9744eb6f9be2a84fa238450432fad9d433/c64dev-aarch64-macos"
  version "20261224.221736"
  sha256 "7dcd65445a35e38d1b90ec99cbb18aef3c13e5bfe7413f2fcbc832c33556352c"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/bf6e0c9744eb6f9be2a84fa238450432fad9d433"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "30c4ec280921f1c6dfe008480d33eb94b44534c18c0a05078f1bb5ed40d3756c"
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
