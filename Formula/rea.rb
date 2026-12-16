# REA is the package this tap exists for: one CLI and MCP server that drives
# native, managed, Android and JavaScript analysis engines and keeps their
# Evidence separate. This formula installs the published npm artifact — the same
# package the upstream installer and the agent plugins use — and links `rea`.
#
# One host gate is relaxed at install time. REA's Wakaru provider is gated to
# Linux x64 (`wakaruHostSupported`) even though the engine ships a darwin arm64
# build and a prlimit-compatible limiter is enough to run it; the patch flips
# only that predicate, in the three bundles that carry it, so the lane can run
# on macOS arm64 with Formula/prlimit-shim.rb and a Wakaru binary. The install
# fails if the predicate moves, so a REA bump cannot silently drop the support,
# and everything else stays upstream's tarball unchanged.
#
# REA verifies one exact release of each engine and reports every other release
# as unverified, so the engines are pinned together with REA rather than tracked
# individually:
#
#   jadx-headless-mcp@0.8.0  0.8.0   src/android/JadxRelease.ts
#                                    (JADX_RELEASE.version)
#   kuna@1.1000              1.1000  src/kuna/KunaRelease.ts
#                                    (KUNA_VERIFIED_VERSION)
#   ghidra                   12.2    src/ghidra/GhidraReleasePolicy.ts
#                                    (SUPPORTED_GHIDRA_VERSION, via ghidra@12.2)
#
# Do not bump those pins by hand: `scripts/bump/rea.py` reads them from the REA
# release tag, re-pins this formula, the `rea-full` variant and both engine
# formulae in one commit, and refuses to build a tap whose Ghidra pin no longer
# matches REA (a Ghidra move also needs a new Ghidra keg with its own native
# build, which no bump script can create). A JADX or Kuna move renames its keg
# and every `jadx-headless-mcp@<release>`/`kuna@<release>` reference with it.
# Hopper is a cask in homebrew-cask
# and is therefore an optional provider, not a dependency. Formula/rea-full.rb
# is the variant that adds every optional integration Homebrew packages and
# installs the `rea`/`rea-agents` launchers that supply their settings; the two
# formulae are alternatives, because both own those commands.
#
# REA's remaining integrations are opt-in and discovered from PATH or a REA_*
# setting (rizin, gdb, objdump, apktool, binwalk, unblob, tshark, WABT, sigrok,
# mitmdump, IDA, JEB and Cutter). They are not dependencies: REA runs without
# them and names the setting for one when a tool is missing. Nothing in REA
# links radare2 or capstone, so neither is declared here.
class Rea < Formula
  desc "Reverse engineer anything from your terminal or agent"
  homepage "https://github.com/morluto/rea"
  url "https://registry.npmjs.org/rea-agents/-/rea-agents-7.1.0.tgz"
  sha256 "a5df17c007fd6a85072a368c9b944f57699185909cdeee690d0ba274cbebf439"
  license "MIT"
  revision 1

  # The analysis engines, all keg-only versioned formulae pinned to the releases
  # above. The unversioned jadx-headless-mcp and kuna formulae track upstream's
  # latest releases for standalone use, so REA must point at these kegs
  # explicitly (see the caveats and test).
  #
  # They are named with their tap because several taps may ship formulae with
  # those names (including this machine's fmu/config-nix), and an unqualified
  # dependency would then refuse to resolve.
  depends_on "fmu/tap/ghidra@12.2"
  depends_on "fmu/tap/jadx-headless-mcp@0.8.0"
  depends_on "fmu/tap/kuna@1.1000"

  # REA itself runs on Node (engines: ^22.23.4 || ^24.22.1 || >=26.12.1) and
  # spawns the Ghidra and JADX bridges as Java processes. Ghidra 12.2 declares
  # Java 25 (application.java.min in its application.properties) and the JADX
  # bridge compiles against a full JDK, so one pinned openjdk@25 serves both.
  depends_on "node"
  depends_on "openjdk@25"

  def install
    # `std_npm_args` repacks the published tarball (dropping its prepare/prepack
    # scripts) and installs it global-style into libexec with its runtime
    # dependencies, which is why the CLI keeps its bundled `dist/` and `skills/`.
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # REA's Wakaru provider refuses every host but Linux x64, although the
    # engine's darwin arm64 build runs under Formula/prlimit-shim.rb. Relax the
    # one predicate that gates it, in every bundle that inlines it (the ESM
    # source, the CLI bundle and the MCP server bundle), and fail the install
    # if the line moved so a REA bump cannot silently drop the lane.
    gate = 'wakaruHostSupported = (platform, arch) => platform === "linux" && arch === "x64"'
    relaxed = "wakaruHostSupported = (platform, arch) => " \
              '(platform === "linux" && arch === "x64") || (platform === "darwin" && arch === "arm64")'
    bundles = libexec.glob("lib/node_modules/rea-agents/dist/**/*.js").select do |file|
      file.read.include?(gate)
    end
    if bundles.length != 3
      odie "REA #{version}: expected the Wakaru host gate in three bundles, found #{bundles.length}"
    end
    bundles.each { |file| inreplace file, gate, relaxed }
  end

  def caveats
    <<~EOS
      REA finds its engines through environment variables. Point them at the
      kegs this formula installed, then run `rea setup` to register your agent
      clients; setup copies the detected values into the registrations it writes,
      so GUI clients inherit them:

        export GHIDRA_INSTALL_DIR="#{formula_opt_libexec("ghidra@12.2")}"
        export REA_KUNA_COMMAND="#{formula_opt_bin("kuna@1.1000")}/kuna"
        export REA_JADX_MCP_JAR="#{formula_opt_libexec("jadx-headless-mcp@0.8.0")}/jadx-headless-mcp.jar"

      `brew install fmu/tap/rea-full` is the alternative for the whole set: it
      installs `rea`/`rea-agents` launchers that supply this block and every
      optional integration setting, so nothing has to be exported. That formula
      and this one are alternatives, because both own those commands
      (`brew info rea-full`).

      `rea doctor --json` reports the analysis engines and the agent
      registrations it can find; the optional integrations are not part of it.

      Java: ghidra@12.2 requires Java 25 (its application.properties sets
      application.java.min=25), and openjdk@25 is the full JDK installed here
      for both the Ghidra and the JADX bridges. REA selects a JDK from
      JAVA_HOME, then PATH, then Homebrew's `opt/openjdk`; if doctor complains
      about the JDK, export JAVA_HOME as

        export JAVA_HOME="#{formula_opt_prefix("openjdk@25")}/libexec/openjdk.jdk/Contents/Home"

      and re-run `rea setup`.

      Hopper is an optional provider and is not part of this dependency set,
      because Hopper ships as a cask:

        brew install --cask hopper-disassembler

      Complete Hopper's demo or licence dialog once in the same login session
      before REA launches it.

      Android analysis needs a full JDK with jdk.compiler (openjdk@25 provides
      it) and the jar above. Ghidra analysis needs the native decompiler, which
      the ghidra@12.2 formula compiles for this host.

      REA's other integrations are optional and read from PATH or their REA_*
      setting, so install only what you use. Rizin (the debugger/Cutter bridge)
      is the one this tap can provide:

        brew install rizin
        export REA_RIZIN_COMMAND="$(brew --prefix rizin)/bin/rizin"

      gdb, objdump, apktool, binwalk, unblob, tshark, WABT, sigrok and mitmdump
      follow the same pattern.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rea --version")

    # The Wakaru host gate must be relaxed in all three bundles, and nowhere
    # else: `brew test` runs after install, so a REA bump that moves the line
    # fails the install above rather than shipping an unpatched keg.
    relaxed = '(platform === "darwin" && arch === "arm64")'
    bundles = libexec.glob("lib/node_modules/rea-agents/dist/**/*.js").count do |file|
      file.read.include?(relaxed)
    end
    assert_equal 3, bundles

    # The engines are pinned together with REA: a different release is reported
    # as unverified, so assert the exact set scripts/bump/rea.py writes.
    assert_match "kuna 1.1000", shell_output("#{formula_opt_bin("kuna@1.1000")}/kuna --version")
    assert_path_exists formula_opt_libexec("jadx-headless-mcp@0.8.0")/"jadx-headless-mcp.jar"
    assert_path_exists formula_opt_libexec("ghidra@12.2")/"Ghidra/application.properties"

    # Ghidra 12.2 requires Java 25 and the JADX bridge a full JDK, so the
    # pinned dependency must provide both `java` and `javac`.
    java_home = Language::Java.java_home("25")
    refute_nil java_home
    assert_path_exists java_home/"bin/java"
    assert_path_exists java_home/"bin/javac"
  end
end
