class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/c6b65ee659662a88dac09be2bee8236d53b030c6/c64dev-aarch64-macos"
  version "20261230.162713"
  sha256 "dbc5dd0c70d561cc38adb72b066dee08f269f158c5cd36f04ac0c7ca4f5f8f6c"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/c6b65ee659662a88dac09be2bee8236d53b030c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "d45f1207b973e83ef09f15eb85c51a8b4c01809c2b03feebaa541b37249921a1"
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
