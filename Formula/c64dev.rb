class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/65022e179f1cdcdc3530ef28cd155635d3a51945/c64dev-aarch64-macos"
  version "20261208.015711"
  sha256 "df41b7591685178b3bc030f391b28dc17605872205d70cb5a6474b2e07ca615d"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/65022e179f1cdcdc3530ef28cd155635d3a51945"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "e035e2917d58cb145ce44b0cbf9db99a3751b0700a774d0fb4f030e74028eacf"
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
