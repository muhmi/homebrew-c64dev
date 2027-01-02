class C64devMacOSRequirement < Requirement
  MINIMUM = "26.5.1".freeze

  fatal true

  satisfy(build_env: false) do
    OS.mac? && Version.new(OS::Mac.full_version.to_s) >= Version.new(MINIMUM)
  end

  def message
    "c64dev requires macOS #{MINIMUM} or newer; this host runs #{OS::Mac.full_version}."
  end
end

class C64dev < Formula
  desc "Commodore development toolchain with a headless emulator"
  homepage "https://github.com/muhmi/homebrew-c64dev"
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/70fc269197f01185adb5c0af8f62569cc6b28e6c/c64dev-aarch64-macos"
  version "20270102.033833"
  sha256 "da9ae873cc1f285101181e19525dc88798e7f58c822bfeaa15cd82cc2d6b91a5"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/70fc269197f01185adb5c0af8f62569cc6b28e6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9bf7b631a29760473cc590f42a3bcf04d3cf325b1b321e099ac6bbd08c2d3dd7"
  end

  depends_on arch: :arm64
  depends_on C64devMacOSRequirement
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
