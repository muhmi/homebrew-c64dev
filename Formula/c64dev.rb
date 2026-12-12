class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/21fc811eb0b70eaf758fd7512228cdc29c885d91/c64dev-aarch64-macos"
  version "20261211.233001"
  sha256 "605d74f331ed3eeffb22b79f15ddb175384ec85fbb4d4fac84a732dc2574974b"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/21fc811eb0b70eaf758fd7512228cdc29c885d91"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "094a9a72f08dc512d99151896ffe6cc56b0ecd9c54a9f2dfe7b9819fd10b1464"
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
