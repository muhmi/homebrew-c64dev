class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/571a1c4ffc15aca2d7ae3c13116c6108771f327f/c64dev-aarch64-macos"
  version "20261219.011115"
  sha256 "bbe6c90b49bd468583830343be5ddf7d431dfaf1515c2d854c6c7b12dc704f38"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/571a1c4ffc15aca2d7ae3c13116c6108771f327f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "001c1fd62289930425f9a1b053b41dd9dad7bce6313ef4590e30552f80f64d48"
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
