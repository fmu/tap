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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1024/kuna-v1.1024-macos-arm64.tar.gz"
      sha256 "85a8b5ffbcf9f32d30c61abccdf2e7165f9216a767e60ba747a134ae682ea867"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1024/kuna-v1.1024-macos-x86_64.tar.gz"
      sha256 "3fb64e9d733201e02ce3be756aa54ed3016a2e6eebd9a5d273e369eabf169167"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1024/kuna-v1.1024-linux-x86_64.tar.gz"
      sha256 "4969ca7510bb4acbb359bd9fa9a3d09d6ec436e892f8547c4844bf090e4fe987"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1024/kuna-v1.1024-linux-arm64.tar.gz"
      sha256 "8ea2e2cf07951ea8a4f62faad243caae5c17c2747b40cb16b67148a047fa58a7"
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
