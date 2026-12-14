class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/811d06c2da3a5dad95492cb6646a77b553971759/c64dev-aarch64-macos"
  version "20261213.234624"
  sha256 "3e73812defcf8e46c267c05b0989a73a7fa0a0ba876fc6b9fffbf6dc64ac5a63"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/811d06c2da3a5dad95492cb6646a77b553971759"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "0f4c83d857230a70bca6607a8780981e39b77b8b4edbc31f58435c4880a4e01a"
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
