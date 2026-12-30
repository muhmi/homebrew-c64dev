class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/6504cba3d885b1dbf90ba5a51004881c463fbea3/c64dev-aarch64-macos"
  version "20261230.102025"
  sha256 "cc64e069387cec2a62d67d8e178f72de8decb9fdecd6de4b4ba8b02efc0af3bd"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/6504cba3d885b1dbf90ba5a51004881c463fbea3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "2a3a63797e010767611ba04a1147ede4e117929bd3eb43a99d4f42530f463083"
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
