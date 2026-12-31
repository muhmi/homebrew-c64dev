class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d42aca82fc10fec2696f20c5ffb895493145e35d/c64dev-aarch64-macos"
  version "20261231.152230"
  sha256 "855c7e56ea68c3721da09e0d4f8b923411e91c7bc69b4a3905d6e0232c7cf55e"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d42aca82fc10fec2696f20c5ffb895493145e35d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "38088f8acb0909173e11123ee3fcdf635760ac1f98a5127bb94446e80db56635"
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
