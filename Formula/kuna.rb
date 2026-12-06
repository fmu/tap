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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1016/kuna-v1.1016-macos-arm64.tar.gz"
      sha256 "65079cb6c0e835b7c8da7c8070f9fcad5bccb5a3987354e0d92c1c3f02678118"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1016/kuna-v1.1016-macos-x86_64.tar.gz"
      sha256 "020075a453635681e445b55f9da4b31a1fac33864001978978e95132915df975"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1016/kuna-v1.1016-linux-x86_64.tar.gz"
      sha256 "ce218f871d6d28e73b5bb6daa15a174ed9ec088bb75bbb3dafca54b1bed44645"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1016/kuna-v1.1016-linux-arm64.tar.gz"
      sha256 "1ead869f0560d977b1a9d26870015b967cca25433617b166fc84a0e8dbab48e1"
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
