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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1022/kuna-v1.1022-macos-arm64.tar.gz"
      sha256 "600a464be7026bfa64afc5718f2518e947e89f5927459663410fa5df01814b43"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1022/kuna-v1.1022-macos-x86_64.tar.gz"
      sha256 "f7bee7023b7f7638cbc164154701f0746382e8bdbdefc8337b9993da74a2f27c"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1022/kuna-v1.1022-linux-x86_64.tar.gz"
      sha256 "1386000bf636d6e14966d24a8835d75145c169779bf82ee3950f2dd97012c435"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1022/kuna-v1.1022-linux-arm64.tar.gz"
      sha256 "5ca52d02a5bffcf7f0ab28092bb96cbe27653f27e949917324f5230b7b2d49c9"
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
