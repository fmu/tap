# Ghidra 12.2, pinned for REA 7.
#
# Ghidra extensions are compiled against one exact Ghidra version, and Ghidra's
# extension loader does not reject a mismatch at startup, so an API move only
# shows up later as a NoClassDefFoundError inside the affected tool. REA 7.0.0
# verifies Ghidra 12.2, so this keg is what Formula/rea.rb points at. The 12.1.4
# keg stays for ghidra-mcp, whose extension is built against that release.
#
# Neither this keg nor ghidra@12.1 is part of the scheduled upstream bump: the
# pin is the point. Move it by hand when REA verifies a new Ghidra release, add
# the matching keg, and point Formula/rea.rb and scripts/bump/rea.py at it. The
# official release archive supplies the Java tree as-is; only the macOS native
# components have to be compiled here (see `install`), so a build is a download,
# an unpack and a short Gradle run.
#
# The archive also carries one x86_64 Mach-O helper of its own,
# Features/FileFormats/data/sevenzipnativelibs/Mac-x86_64/lib7-Zip-JBinding.dylib.
# Homebrew's audit flags that as a non-native binary on Apple silicon, but it is
# upstream's 7-Zip binding rather than something this build produced, so
# audit_exceptions/mismatched_binary_allowlist.json records it; removing it would
# silently drop 7-Zip archive support.
class GhidraAT122 < Formula
  desc "Software reverse engineering framework (pinned for REA 7)"
  homepage "https://ghidra-sre.org/"
  url "https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_12.2_build/ghidra_12.2_PUBLIC_20261016.zip"
  version "12.2"
  sha256 "2c2cd776db3c1f6a097ba418922378ac3649cadd5e844a6f5f088ae628a7be67"
  license "Apache-2.0"
  revision 1

  keg_only :versioned_formula

  # Ghidra 12.2 declares application.java.min=25, so the wrapper scripts and the
  # native build need the JDK 25 keg (GhidraMCP's 12.1.4 keg stays on 21).
  depends_on "openjdk@25"

  def install
    # Homebrew drops the single top-level directory for archives that have one;
    # older/newer unpack strategies differ, so accept both layouts.
    root = Pathname.glob("ghidra_*_PUBLIC").first
    tree = root || Pathname.pwd

    # The public release archive ships native components for Windows and Linux
    # only; on macOS they are user-built (GettingStarted.md, "Building Native
    # Components"). That is not optional here: the decompiler runs as a native
    # process, and the tooling this keg exists for drives it, so an unbuilt keg
    # can list symbols but cannot decompile anything. The release tree is complete and
    # carries the pinned Gradle wrapper, so the documented command is all that
    # is needed; the outputs go next to the release's Windows/Linux binaries,
    # where Ghidra looks after the build/ directory is removed.
    if OS.mac?
      platform = Hardware::CPU.arm? ? "mac_arm_64" : "mac_x86_64"
      ENV["JAVA_HOME"] = Language::Java.java_home("25")
      ENV.prepend_path "PATH", "#{ENV["JAVA_HOME"]}/bin"
      # Keep the wrapper download and its caches inside the build directory.
      ENV["GRADLE_USER_HOME"] = (buildpath/".gradle-home").to_s

      Dir.chdir((tree/"support"/"gradle").to_s) do
        system "bash", "./gradlew", "buildNatives", "--no-daemon"
      end

      Pathname.glob("#{tree}/**/build/os/#{platform}/*").each do |binary|
        module_dir = binary.dirname.parent.parent.parent
        (module_dir/"os"/platform).mkpath
        cp binary, module_dir/"os"/platform/binary.basename
      end
      rm_r(tree/"support"/"gradle"/".gradle")
      Pathname.glob("#{tree}/**/build").each { |dir| rm_r(dir) }
    end

    libexec.install Dir[root ? "#{root}/*" : "*"]

    (bin/"ghidraRun").write_env_script libexec/"ghidraRun",
                                       Language::Java.overridable_java_home_env("25")
    (bin/"pyghidraRun").write_env_script libexec/"support/pyghidraRun",
                                         Language::Java.overridable_java_home_env("25")
    (bin/"analyzeHeadless").write_env_script libexec/"support/analyzeHeadless",
                                             Language::Java.overridable_java_home_env("25")
  end

  test do
    assert_match "application.version=12.2",
                 (libexec/"Ghidra/application.properties").read

    assert_match "openjdk@25", (bin/"ghidraRun").read

    if OS.mac?
      platform = Hardware::CPU.arm? ? "mac_arm_64" : "mac_x86_64"
      assert_predicate libexec/"Ghidra/Features/Decompiler/os"/platform/"decompile",
                       :executable?
    end
  end
end
