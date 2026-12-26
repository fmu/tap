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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1025/kuna-v1.1025-macos-arm64.tar.gz"
      sha256 "e222b461ba9e31381cba21a53720ac00653a074ac5503b9bd214f1a8e4b60aa9"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1025/kuna-v1.1025-macos-x86_64.tar.gz"
      sha256 "d8ea74a88b732b60c129d7205130eb67da4fd79d08cf0752fc7a3c83f42553ac"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1025/kuna-v1.1025-linux-x86_64.tar.gz"
      sha256 "675a08ef7685e11a64b2765858fca5949915c0b686660afc63e8f109e0b3dde0"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1025/kuna-v1.1025-linux-arm64.tar.gz"
      sha256 "584742a3d594317c5c2b10197221856eddfddbc3d4b9030223d0ec4dd6c855b5"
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
