class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/0af82d9c56a39596e87231ef45965a936f834fe8/c64dev-aarch64-macos"
  version "20261217.001249"
  sha256 "43cf5a8c16826b683ee90950b497760d9ac90807fcb33f5113280ed9624e35c4"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/0af82d9c56a39596e87231ef45965a936f834fe8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "d4212f9f2e4c25ef2e246143df75919aeeba400ae7c2fd9779fe9f0e901d6102"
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
