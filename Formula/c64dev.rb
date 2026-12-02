require_relative "../lib/private_release_download_strategy"

class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://github.com/muhmi/c64tools/releases/download/c64dev-prebuilt-5a211c6/c64dev-5a211c6-darwin-arm64.tar.gz",
      using: PrivateReleaseDownloadStrategy
  version "20260523.160440"
  sha256 "8e53d2c12e5dfde4a6ecbac01a3e64231d3f80af3bfc84ca674af51bf65ab789"
  license :cannot_represent

  depends_on arch: :arm64
  depends_on :macos

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"c64dev"
  end

  post_install_steps do
    run "/usr/bin/codesign",
        args:           ["--force", "--sign", "-", "{{libexec}}/c64dev"],
        writable_paths: ["libexec/c64dev"]
  end

  test do
    (testpath/"proof.asm").write "* = $1000\nlda #6\nrts\n"
    system bin/"c64dev", "asm", "proof.asm", "-o", "proof.prg"
    assert_equal [0x00, 0x10, 0xa9, 0x06, 0x60], (testpath/"proof.prg").binread.bytes
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", libexec/"c64dev"
    refute_match "com.apple.quarantine", shell_output("/usr/bin/xattr -lr #{libexec}")
  end
end
