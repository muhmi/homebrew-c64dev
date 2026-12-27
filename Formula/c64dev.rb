class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/fd6103f9d4dd944c6082d3600170fff0921d2e07/c64dev-aarch64-macos"
  version "20261227.151449"
  sha256 "f7bab84acd5fe78d412a879d1155e9693aff90a8f8a5801e8c33de1c905f9f6f"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/fd6103f9d4dd944c6082d3600170fff0921d2e07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "f6ead183bbc020f60c1551b6147e2f2b09f0928bcdd1fe035ac39efd2342db51"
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
