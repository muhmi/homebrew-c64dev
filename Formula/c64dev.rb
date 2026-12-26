class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/e89cd393c7a6fdd72b5bb12a8eb688f790573b38/c64dev-aarch64-macos"
  version "20261226.005452"
  sha256 "654938cb7d3d96d2b6161f99f44cbbe524695eb5a505f0bca56743f83b0228de"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/e89cd393c7a6fdd72b5bb12a8eb688f790573b38"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "e95d48172fc51afbdbca742d4fa8aca68858dab02e2bfd1153a16dbd36d64992"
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
