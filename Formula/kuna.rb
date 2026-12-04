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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1014/kuna-v1.1014-macos-arm64.tar.gz"
      sha256 "f1c7da24b31f4090c67a5628e6039701f2ad6d0e25bc57ab8b6fcc7bf1d60595"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1014/kuna-v1.1014-macos-x86_64.tar.gz"
      sha256 "6a6bb79358df12297d6f62ada03cc123e2d7ad5eada0f7b35facbd3681f54a72"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1014/kuna-v1.1014-linux-x86_64.tar.gz"
      sha256 "718c936c158d546f8184ab54e6082c62d720ca2f280239dde01582735ebf88ae"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1014/kuna-v1.1014-linux-arm64.tar.gz"
      sha256 "c1a04da351e4659c408aa51857fbc3719e44bf5e66094d56c7ab9691c6cb0b2c"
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
