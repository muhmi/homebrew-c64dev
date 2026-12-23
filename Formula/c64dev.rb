class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/706dc2524a782caa62374b84a16c47d6a8ea7c2c/c64dev-aarch64-macos"
  version "20261223.004007"
  sha256 "6a39406bb7e3bdb0ba448e73c9d5f4386ab71a4e2faca10bfc6d2a9f0f7f668a"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/706dc2524a782caa62374b84a16c47d6a8ea7c2c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "141e507734fc11afddfb16fac44f641f1d5f0f6b59469d68df9e205e801044d4"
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
