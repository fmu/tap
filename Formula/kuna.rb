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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1013/kuna-v1.1013-macos-arm64.tar.gz"
      sha256 "a9cdd2d7b09ff5f07f7ea940f7a45eba728ab6d3e0c63784c9c0466eff5d6cda"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1013/kuna-v1.1013-macos-x86_64.tar.gz"
      sha256 "9618b1682ece69cdfa2ba47099d9c4c717b880711797968f4693530fac825b3e"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1013/kuna-v1.1013-linux-x86_64.tar.gz"
      sha256 "10e43d33096be53a9bdbb98c238b068f72069d9650f57c8b9c0b0e552e250ae2"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1013/kuna-v1.1013-linux-arm64.tar.gz"
      sha256 "3503450c0a114b7b3a458397676013ccc80cf9b669de0171de1c7dc20a97e4c1"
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
