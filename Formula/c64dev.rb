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
  url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/ead3ddc9334d44a2e0dc823ec33dc0e3c87588a9/c64dev-aarch64-macos"
  version "20270102.095956"
  sha256 "d0a85d86717a6bfe9df06090198f1e73170579f55736d992484201e365b4c217"
  license :cannot_represent

  bottle do
    root_url "https://storage.googleapis.com/hordeumvulgare-c64/c64dev/ead3ddc9334d44a2e0dc823ec33dc0e3c87588a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "ba4876553dffd8319d781b23022d5ad6831d0722bd49d60e5a36eda4beeff0a1"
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
