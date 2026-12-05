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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1015/kuna-v1.1015-macos-arm64.tar.gz"
      sha256 "32759d29559fb80c2565134d904c91990a3538c238c399efe12a06e9ef0d8e16"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1015/kuna-v1.1015-macos-x86_64.tar.gz"
      sha256 "a5a489012c81144c0a9051362ecec59fcc96f234f9c63d5a259c36febdcc5d8a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1015/kuna-v1.1015-linux-x86_64.tar.gz"
      sha256 "f8598df140b6df48c7d516b35172697d88fc8121fc78312674b5cba42b9600e2"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1015/kuna-v1.1015-linux-arm64.tar.gz"
      sha256 "6bc343b58b90f9c6cfd439fe4a4290a24f77096f2cf778acf287e518de49e522"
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
