class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/eed123d5945947f4861cba6fd1b53fa049712b3f/c64dev-aarch64-macos"
  version "20261223.182450"
  sha256 "5f5f00e8eec78bc5859341c5589bc10c56ebdfd09839c1b62480a2c5ca6ea74e"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/eed123d5945947f4861cba6fd1b53fa049712b3f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "1ba6826b35262d3f0020946e3584067be7800940bb9296155ae14c2c6e5b0ac3"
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
