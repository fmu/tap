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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1023/kuna-v1.1023-macos-arm64.tar.gz"
      sha256 "90e28f31e281e7322a396e280ba745419739a5a19a33b64bcfa594d2f2958e14"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1023/kuna-v1.1023-macos-x86_64.tar.gz"
      sha256 "25abd93ec6dde1b95edc4373022c4651d26cfd5b0c329baaf4547e4c3971cd55"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1023/kuna-v1.1023-linux-x86_64.tar.gz"
      sha256 "d25a3b33afc2e91a3ec9729a291e186dd79a66a449b41f6db63b89e1e9820a13"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1023/kuna-v1.1023-linux-arm64.tar.gz"
      sha256 "8833a1409ca0f8f8f58a7285bb4778b4816b8d4052cd0831cd9b58dd4e731cd4"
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
