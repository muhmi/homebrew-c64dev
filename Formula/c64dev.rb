class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/bb1e760d9bfcf7202bdf69be0cb201dc5771c033/c64dev-aarch64-macos"
  version "20261229.045804"
  sha256 "3f8d4aba779c8e9b12113a548de7b893b05cceafcacf6c10f6ea6f3bdfe5605f"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/bb1e760d9bfcf7202bdf69be0cb201dc5771c033"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "5c382454c1fc9120c9be75fd69354d10566467321a126f58d731c4aef9295a4e"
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
