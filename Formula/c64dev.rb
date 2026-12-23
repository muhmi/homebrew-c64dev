class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/1bc4b553de98b61deb87f7ba032c475e72807eb6/c64dev-aarch64-macos"
  version "20261223.014821"
  sha256 "92a9ef907c49fd52665a3a42c315949f836af5bf879f0ce3ba6ae3dd49a48f46"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/1bc4b553de98b61deb87f7ba032c475e72807eb6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9caf2bfb9eba559502911f6b848f08ab0d8a81dcee1ac014b1a641b45e614396"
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
