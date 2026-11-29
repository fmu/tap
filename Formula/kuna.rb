# Latest upstream release of Kuna, the agent-first decompiler. REA pins the
# release it verifies in Formula/kuna@<release>.rb; this formula tracks upstream's
# latest release for standalone use and is bumped by `scripts/bump/kuna.py`.
#
# The release is one self-contained executable per platform; it links only the
# system libraries, so there is nothing to compile and nothing else to depend on.
class Kuna < Formula
  desc "Agent-first decompiler for x86-64, AArch64 and ARM binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1010/kuna-v1.1010-macos-arm64.tar.gz"
      sha256 "f7cc3b18640cf4bdfec3c3aaaa555c39099da1876c6ff160a78b7f3397ac137f"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1010/kuna-v1.1010-macos-x86_64.tar.gz"
      sha256 "dd7cca549fc928cc7a99515cf3d4a620aca75b19863ad2d07e49edc2bc7bf9ce"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1010/kuna-v1.1010-linux-x86_64.tar.gz"
      sha256 "4b5a1b6a673b6c0d7d19849a66c269b1541f229c6c9d3dbc035735f70dc0c861"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1010/kuna-v1.1010-linux-arm64.tar.gz"
      sha256 "6f0df021d65a5598280669f42389ccd2749e154618c18c8458c307cc336d7b3e"
    end
  end

  def install
    bin.install "kuna"
    doc.install "LICENSE", "NOTICE"
  end

  test do
    assert_match "kuna #{version}", shell_output("#{bin}/kuna --version")
  end
end
