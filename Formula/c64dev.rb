class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/adb784d5e54d4f662f48e8a660acc9e57e2ca31b/c64dev-aarch64-macos"
  version "20261229.191811"
  sha256 "d600771773e5f7de2777959807856425267da48b06cde81b8e88d67d4ca27b6c"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/adb784d5e54d4f662f48e8a660acc9e57e2ca31b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "8885e3d4649614fac18c3a85c9fe4445445afbab3dc60c7a154c8a66ef32c43d"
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
