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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1018/kuna-v1.1018-macos-arm64.tar.gz"
      sha256 "aa6604ffa1fc05d93ff23d7ced2203feb30ac621f6399ec2a0ff7175a73821b1"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1018/kuna-v1.1018-macos-x86_64.tar.gz"
      sha256 "cd9093e8676655a7ecdbf24ef476d7ecd1686ba5224e5d57856f802000cba42b"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1018/kuna-v1.1018-linux-x86_64.tar.gz"
      sha256 "05e7d9170e6007b9bbb14625f4489db6b930e4e36736442cbf6909c8369d8696"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1018/kuna-v1.1018-linux-arm64.tar.gz"
      sha256 "c10b5b361fc77f210b8256a6a59c49bfa927735b887bfba1944b899f075e9f68"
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
