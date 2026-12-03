# Wakaru 1.14.0, pinned.
#
# REA drives Wakaru through REA_WAKARU_COMMAND for `recover_javascript_sources`.
# It accepts Wakaru ^1.13.0 but verifies its report parser against 1.14.0: the
# provider contract names that release, and every other accepted release makes
# each result carry a "parser was not verified against that release" limitation.
# The pin is therefore the point, like kuna@<release> and jadx-headless-mcp@<release>:
# the bundle should not ship results with that limitation.
#
# REA's Wakaru provider runs on Linux x64 only (`wakaruHostSupported` in
# src/javascript/recovery/WakaruCommand.ts), so Formula/rea-full.rb depends on
# this keg and sets REA_WAKARU_COMMAND only on that host. The keg itself carries
# upstream's macOS arm64 and Linux arm64 binaries too — useful standalone, but
# they do not enable the provider.
#
# Unlike the other engine pins, this one is bumped by hand: REA names the
# verified release in documentation rather than in a version constant that
# `scripts/bump/rea.py` could read, so the scheduled bump leaves this formula
# alone (like ghidra@12.1). Update it when REA verifies a newer release.
#
# The versioned name keeps the keg-only install next to whatever `wakaru` another
# tap may ship, and makes the pin visible in the `depends_on`. Upstream publishes
# one self-contained executable per platform, so there is nothing to compile and
# nothing else to depend on; there is no macOS x86_64 archive.
class WakaruAT1140 < Formula
  desc "JavaScript deobfuscator and unpacker, pinned for REA"
  homepage "https://github.com/pionxzh/wakaru"
  license "Apache-2.0"

  keg_only :versioned_formula

  on_macos do
    on_arm do
      url "https://github.com/pionxzh/wakaru/releases/download/v1.14.0/wakaru-darwin-arm64.tar.gz"
      sha256 "a2b363828a02771dfae31dec2d16d79c3030c6bab4d2865b44d77871f4f3e58a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/pionxzh/wakaru/releases/download/v1.14.0/wakaru-linux-x64.tar.gz"
      sha256 "db0e620034723195ab426e94d00d55dbd8fd0106a928ada2563f1103196d09fa"
    end

    on_arm do
      url "https://github.com/pionxzh/wakaru/releases/download/v1.14.0/wakaru-linux-arm64.tar.gz"
      sha256 "728456b3a5b8cf41c70b003c816124235ffe4694d9eec62eb4e35b94943357a4"
    end
  end

  def install
    bin.install "wakaru"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wakaru --version")
  end
end
