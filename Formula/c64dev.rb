class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/c70564fc020b3e4634edbe9365ed7c4d0d73cabf/c64dev-aarch64-macos"
  version "20261208.005932"
  sha256 "8187851176b12b5848ed07d489b96081160234b63e4be874294595535500a6d9"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/c70564fc020b3e4634edbe9365ed7c4d0d73cabf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "cd5f95edc4590d404c15229c8d4a97b83c960f67e319cd60cd7eefa52d013198"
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
