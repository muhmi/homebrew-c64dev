class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/7d41f3b03988eb02706605066ae6192fd7610eed/c64dev-aarch64-macos"
  version "20261225.230516"
  sha256 "c978a035aa0a58ea33526e081583b09ee091df945e19bbecb6871fd445d755a8"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/7d41f3b03988eb02706605066ae6192fd7610eed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "cfd731ea6806ca5d1963ddc10de2ffe1044368dee0c79b065aab0bd5b3c08891"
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
