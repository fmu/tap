# Kuna is pinned to the release REA verifies (src/kuna/KunaRelease.ts,
# KUNA_VERIFIED_VERSION); REA reports every other release as unverified, so the
# pin is the point even though upstream moves faster. `scripts/bump/rea.py`
# re-pins this keg together with REA, never from Kuna's own release feed, and
# renames it to kuna@<new release> when REA verifies a different one.
#
# The versioned name keeps the keg-only install next to whatever `kuna` another
# tap may ship, and makes the pin visible in every `depends_on` that uses it. The
# unversioned Formula/kuna.rb tracks upstream's latest release for standalone
# use; this keg is what REA is pointed at, and it is keg-only so the latest
# install never shadows it on PATH.
#
# The release is one self-contained executable per platform; it links only the
# system libraries, so there is nothing to compile and nothing else to depend on.
class KunaAT11000 < Formula
  desc "Agent-first decompiler for x86-64, AArch64 and ARM binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  license "Apache-2.0"

  keg_only :versioned_formula

  on_macos do
    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1000/kuna-v1.1000-macos-arm64.tar.gz"
      sha256 "e88eaa860d69706a6d9c2ef28af227424335667397cca55285c9969f58620133"
    end

    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1000/kuna-v1.1000-macos-x86_64.tar.gz"
      sha256 "91c26c3a1a0c5fcf7806d5847759c5062fffdc634fbc357a71a89cea352e4f23"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1000/kuna-v1.1000-linux-x86_64.tar.gz"
      sha256 "21655687410a8e5782ac0c28b38417406127286b4dd49b35b9f109d85b621099"
    end

    on_arm do
      url "https://github.com/Noelo-Lab/kuna/releases/download/v1.1000/kuna-v1.1000-linux-arm64.tar.gz"
      sha256 "7e530c360cf4ecd529c8879b2dbcdca40201e18fdcc2002ae5ac8cf172fe16b5"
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
