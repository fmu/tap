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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1017/kuna-v1.1017-macos-arm64.tar.gz"
      sha256 "df2e7108a86fd0b60c10e2a1b9961e8ad39270a77fb033a523aa8eb3f82cefd7"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1017/kuna-v1.1017-macos-x86_64.tar.gz"
      sha256 "4b4531fab2daf449d03210312a08be2513cb0bbc701a4e821349447a1faddf60"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1017/kuna-v1.1017-linux-x86_64.tar.gz"
      sha256 "3118b06a0c1e2091d634dac51a02fe08de310d1637b4363847e92dfb6dad71fd"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1017/kuna-v1.1017-linux-arm64.tar.gz"
      sha256 "470f2691c34c9102c5e868bd790bc73342b73f3223b9dd7747d9239258af2cd6"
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
