require_relative "../lib/private_release_download_strategy"

class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://github.com/muhmi/c64tools/releases/download/c64dev-2a1261e50ce9f1e92fa5ecc864deb06ff6219ab0/c64dev-2a1261e50ce9f1e92fa5ecc864deb06ff6219ab0-aarch64-macos.tar.gz",
      using: PrivateReleaseDownloadStrategy
  version "20261203.025039"
  sha256 "eb9b224a25534703f0b6f90e9d904cb581d62ab62e5386ee5c7a18def7c99c1c"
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
