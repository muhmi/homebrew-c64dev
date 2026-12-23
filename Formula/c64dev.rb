class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/65c8d0d92e562f2239cece452a076b01b23856cf/c64dev-aarch64-macos"
  version "20261223.202315"
  sha256 "d5b88ab02e7476283502798754a1c141065d74e30880c19b81d8b5fc541f99ee"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/65c8d0d92e562f2239cece452a076b01b23856cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "8608dfc9885cb97ab0c6af638961986cb4df47d0a78a63f71dc2c7f1187e3e3d"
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
