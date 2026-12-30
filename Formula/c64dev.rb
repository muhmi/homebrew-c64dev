class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/61de84c15d70e8408d227743d3207b4d6b0d6131/c64dev-aarch64-macos"
  version "20261230.043414"
  sha256 "b73db7c34e507256ff15ee4101dc0a57da4692c4602cbbc41cf67520af9b3b2d"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/61de84c15d70e8408d227743d3207b4d6b0d6131"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "ad55ce3715667741633c058899132858a504075689141e4c84fbe4f182195af9"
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
