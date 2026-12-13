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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1019/kuna-v1.1019-macos-arm64.tar.gz"
      sha256 "6aaf525973971a3bc3e6d5c21fd72304a2ae8cc93512c7cf7c289b03346e8fd0"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1019/kuna-v1.1019-macos-x86_64.tar.gz"
      sha256 "ce3ef81d2a86a1a4f98139e257a15a05a8aabe22653c2272e2d9757ffe226980"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1019/kuna-v1.1019-linux-x86_64.tar.gz"
      sha256 "d05173c07026dd2385cf6d99efdb765a7b2c26c064625bd6f1b064a3445bb552"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1019/kuna-v1.1019-linux-arm64.tar.gz"
      sha256 "2a903594f720629ec0725a5ba8115a9084f2e7f5e6eb8cb9b88a37dd9f2e411a"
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
