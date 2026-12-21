class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/eef7fc1a36095cab19b998b8e9fd7157bba8da9b/c64dev-aarch64-macos"
  version "20261221.034357"
  sha256 "7e9204ffa9c2a252acf00cfe21d6d5ea6525b4a500d41cf2bb63758b24ffd3a9"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/eef7fc1a36095cab19b998b8e9fd7157bba8da9b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "261453b99b6d02d39cbdfc010b5807901a12494ba5576b1fc3914beef9778580"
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
