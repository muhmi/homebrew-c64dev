require_relative "../lib/private_release_download_strategy"

cask "c64dev" do
  version "20261203.115201"
  sha256 "6d55845b98d29d9d1ce06c60e2e81a208aa581e0f3e01b121194a68f7b99e36a"

  url "https://github.com/muhmi/c64tools/releases/download/c64dev-1d86c1459c6f7df4aea92b10fb37df865f7951a6/c64dev-1d86c1459c6f7df4aea92b10fb37df865f7951a6-aarch64-macos.tar.gz",
      using: PrivateReleaseDownloadStrategy
  name "c64dev"
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/c64tools"

  auto_updates true
  depends_on arch: :arm64

  binary "c64dev"

  postflight do
    system_command "/usr/bin/xattr", args: ["-d", "com.apple.quarantine", "#{staged_path}/c64dev"]
  end
end
