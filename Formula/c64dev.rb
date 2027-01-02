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
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/615c6101ac1f250940bd269dfd58bc0e55a4166f/c64dev-aarch64-macos"
  version "20270102.053450"
  sha256 "4e0df55277877638d731516913fe1cead004c15b672f82ef842bc797f3c9caff"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/615c6101ac1f250940bd269dfd58bc0e55a4166f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "a9ea40289aa1a06238087be93e3d8593a0f2d77f19c12889e768a9f6c27002d4"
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
