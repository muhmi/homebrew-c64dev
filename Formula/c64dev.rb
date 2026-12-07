class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/01229ea84d10a9db38aface3362d65ec2ffbd830/c64dev-aarch64-macos"
  version "20261206.234823"
  sha256 "afaa7afe47227a8a202ce17f03baff20b1e1f958bb32c77d8ae1e26ed5820d73"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/01229ea84d10a9db38aface3362d65ec2ffbd830"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "fa0d3dde6aa33e79d29b78ec831d361889b8e039119d04f55a241ad06d5d378f"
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
