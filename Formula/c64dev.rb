class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d445a800efbe93369f5e423523f1eda8e41af3ef/c64dev-aarch64-macos"
  version "20270102.014156"
  sha256 "b9dff15f8dbd7a14400fa1058011dd05d90e9f5bc842d577c3a40b3d81cdaf0a"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/d445a800efbe93369f5e423523f1eda8e41af3ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "c68b4a3b14cd5d48b035593ee9b3026531194a15abc6e9b31a71be2ad85f3999"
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
