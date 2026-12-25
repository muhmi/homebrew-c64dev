class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/992df53c44ec5b83f873802a4d41ede8a4d26a27/c64dev-aarch64-macos"
  version "20261225.024459"
  sha256 "7ebabe26b84ee5febb767e246c3e3beba50340d8555b984abcc183d5a4eb7bd9"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/992df53c44ec5b83f873802a4d41ede8a4d26a27"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "3c1697f360698c92c3369a7624583eade8e06b4bcec1878421a0aa527e54b097"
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
