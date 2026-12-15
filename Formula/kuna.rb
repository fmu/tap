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
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1021/kuna-v1.1021-macos-arm64.tar.gz"
      sha256 "9b23d4a2f756eb84a89724bf69bfa100326fc9aa20aa87e626c14cf6b334de5e"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1021/kuna-v1.1021-macos-x86_64.tar.gz"
      sha256 "cbc03f9f94075ae2e63b9af7afdf0a2e931961a52583e0df0ca6f64e80f2e9fa"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1021/kuna-v1.1021-linux-x86_64.tar.gz"
      sha256 "43f6ebbc091735f6a91a28032d36ae0be4ee8299b362d85bade74aa5c0a7b57f"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1021/kuna-v1.1021-linux-arm64.tar.gz"
      sha256 "ace297f59f24aa3b3a4f8e10cf1dad96769179968c74af75b5ed3bb5be8eb9b1"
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
