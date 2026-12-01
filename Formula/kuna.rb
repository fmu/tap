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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1011/kuna-v1.1011-macos-arm64.tar.gz"
      sha256 "d507f28bcef7f409c5c55b9216635ca8a0256b6fb01eb28eccc1e79843740229"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1011/kuna-v1.1011-macos-x86_64.tar.gz"
      sha256 "1bc4d7c8d806f2870d6a85cf2cfff9e8f5469adc5b89c5fe39882a878f914f44"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1011/kuna-v1.1011-linux-x86_64.tar.gz"
      sha256 "a68a8cad18706496c006acfe3ff791ebb9b151fee472e0f2857274d8e00d0272"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1011/kuna-v1.1011-linux-arm64.tar.gz"
      sha256 "fe257fbf65a55e60c326a4f0a8eacddb4f73a170103a682fd8cc899049472ec2"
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
