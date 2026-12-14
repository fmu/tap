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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1020/kuna-v1.1020-macos-arm64.tar.gz"
      sha256 "848a624f8e351d652426cdefa53c090afb61c3fec131e3042eb2d059e7ead24d"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1020/kuna-v1.1020-macos-x86_64.tar.gz"
      sha256 "f62c0de0920c7049e0b1416b64b386c1c15b00b5bb8a325cf1439314a4322405"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1020/kuna-v1.1020-linux-x86_64.tar.gz"
      sha256 "7dbd0de9b38745cfb0dca4fbe36d4f21788286a30dc05542e0274d5677590419"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1020/kuna-v1.1020-linux-arm64.tar.gz"
      sha256 "7a3fb3498450001b6a0f2e237e6627a6886af956b1dd8ab5f81744bef3f300b5"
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
