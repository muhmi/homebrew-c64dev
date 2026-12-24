class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/1fc8392d158ddfd5eded9beed451b8f536fee132/c64dev-aarch64-macos"
  version "20261224.201115"
  sha256 "5dd0dff577817d2273eb70e425d0b7e9fd1feba5cfa2ab7631be19710315c816"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/1fc8392d158ddfd5eded9beed451b8f536fee132"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "c69ee03ed9e3a13c43f257582ba2e0cac892850d423c13204a07b5d9b92b5a61"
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
