class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/a4079a222506200aabb4e368be2ccc6674d466e7/c64dev-aarch64-macos"
  version "20261220.222634"
  sha256 "38af248fcd429134070a5ae27e837806bc16878221ab8af7fd320408dbcb5917"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/a4079a222506200aabb4e368be2ccc6674d466e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "ca80267000889e60da2e283cc4efe2ddc6efd8756c5e81ad290beb09d638be9c"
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
