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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1009/kuna-v1.1009-macos-arm64.tar.gz"
      sha256 "3f14bd680a76795a4ea56139e4e4adf573a76a728c4b4fba66bf6bb2a78461c3"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1009/kuna-v1.1009-macos-x86_64.tar.gz"
      sha256 "f3d82667925861f8ca1c3980ee802a1d24856afb19359d771789f5f69db0959f"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1009/kuna-v1.1009-linux-x86_64.tar.gz"
      sha256 "ed3dc23947ec6295273c072076a2986b9e6ca54771a72872ae82390d0e5d18a3"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1009/kuna-v1.1009-linux-arm64.tar.gz"
      sha256 "a0da9dcc562eacfce1714f6047ef15b112d678e4dd5b419d24badab9c61173bb"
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
