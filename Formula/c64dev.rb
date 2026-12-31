class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/da374144dff83b03f49568723a93e5a77383cb31/c64dev-aarch64-macos"
  version "20261231.184933"
  sha256 "6ef37db9d7ac33d252b237e6e2f8e9dee1992f67e2559f0c69761b7b92f4f395"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/da374144dff83b03f49568723a93e5a77383cb31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "5be4960fe3746b5b428e8eb8b6bc1df4357dbffe26ffbe0a8ab2615d77262295"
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
