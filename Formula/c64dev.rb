require_relative "../lib/private_release_download_strategy"

class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"
  url "https://github.com/muhmi/c64tools/releases/download/c64dev-prebuilt-5a211c6/c64dev-5a211c6-darwin-arm64.tar.gz",
      using: PrivateReleaseDownloadStrategy
  version "20260523.160440"
  sha256 "8e53d2c12e5dfde4a6ecbac01a3e64231d3f80af3bfc84ca674af51bf65ab789"
  license :cannot_represent

  depends_on "gh" => :build
  depends_on arch: :arm64
  depends_on :macos

  def install
    libexec.install "c64dev", "lib"
    bin.install_symlink libexec/"c64dev"
  end

  test do
    assert_match "c64dev", shell_output("#{bin}/c64dev --help")
    refute_match "com.apple.quarantine", shell_output("/usr/bin/xattr -lr #{libexec}")
  end
end
