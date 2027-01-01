class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/1844fabde67b3463c08d114f21773d8ba7820b45/c64dev-aarch64-macos"
  version "20270101.120321"
  sha256 "fdb88025da1237c40f050057a7076e512e8e870a0a3b293c584f8fbb4bb76d64"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/1844fabde67b3463c08d114f21773d8ba7820b45"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "724197bda97cd4dc3317e90ef6eeacee207704534e0ea7eb640a385bb7d7c521"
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
