# rea-full is the "everything Homebrew can install" variant of Formula/rea.rb:
# it depends on REA and on every optional analysis integration Homebrew carries
# as a formula, and it installs the `rea` and `rea-agents` launchers that supply
# the settings for all of them, so one `brew install` produces a REA that needs
# no shell profile.
#
# Where each provider comes from:
#
#   rizin       rizin        REA_RIZIN_COMMAND (debugger and Cutter bridge)
#   gdb         gdb          REA_GDB_COMMAND
#   apktool     apktool      REA_APKTOOL_COMMAND
#   binwalk     binwalk 3.1  REA_BINWALK_COMMAND
#   tshark      wireshark    REA_TSHARK_COMMAND and REA_CAPINFOS_COMMAND
#   unblob      unblob       REA_UNBLOB_COMMAND (firmware extraction)
#   WABT        wabt 1.0.42  REA_WABT_BIN_DIRECTORY (absolute directory)
#   sigrok      sigrok-cli   REA_SIGROK_COMMAND
#   Wakaru      wakaru@1.14.0 REA_WAKARU_COMMAND (Linux x64, macOS arm64)
#   YARA        yara         REA_YARA_COMMAND (caller-supplied rule files)
#   ILSpy       ilspycmd     REA_ILSPY_CMD_PATH (managed decompilation)
#   pwntools    pwntools@4.15.0 REA_PWNTOOLS_PYTHON (Linux x64 only)
#   adb         android-platform-tools cask
#                            REA_ADB_PATH (Android Device Bridge)
#
# The launcher also points REA at the pinned engines of the rea keg it depends
# on (`ghidra@12.2`, `kuna@1.1000`, `jadx-headless-mcp@0.8.0`) and at the
# openjdk@25 that Ghidra 12.2 requires and the JADX bridge compiles against.
# `brew info rea` documents the same settings for the unconfigured CLI.
#
# Wakaru is the one conditional integration. REA runs it on Linux x64 natively;
# on macOS arm64 it runs through the host-gate relaxation Formula/rea.rb applies
# plus Formula/prlimit-shim.rb, because Darwin has no util-linux prlimit and
# REA's provider would otherwise refuse the host. The dependency and the two
# settings exist exactly on those hosts; on Intel Macs and Linux arm64 the
# provider stays unavailable and the bundle adds nothing for it.
#
# adb and mitmdump come from casks: a formula cannot depend on one (Homebrew
# rejects `depends_on cask:` with "Unsupported special dependency"), so the
# launcher applies REA_ADB_PATH and REA_MITMDUMP_COMMAND only while the linked
# binaries are present. REA prefers an absolute setting over PATH, so a baked
# path would otherwise outlive an uninstalled cask and hide a tool the user
# installed elsewhere; guarding them also means installing the cask later needs
# no reinstall of this keg.
#
# The launcher also discards a nix-store `DEVELOPER_DIR`/`SDKROOT` redirect.
# A nix or direnv shell exports those from nixpkgs' apple-sdk, which carries no
# Swift compiler, while REA compiles its embedded native helpers with `xcrun`:
# the provider checks otherwise fail with "error: tool 'swiftc' not found" even
# though the Command Line Tools provide /usr/bin/swiftc. Only nix-store values
# are dropped, so a deliberately selected Xcode keeps working.
#
# `rea` and `rea-full` both provide `bin/rea` and `bin/rea-agents`: they are
# alternatives, not additions. Homebrew treats a `-full` sibling as one link
# family, so installing rea-full on top of rea replaces the plain commands with
# these launchers and reports the overwritten links, and installing rea again
# takes them back. Uninstalling rea-full leaves rea installed but unlinked:
#
#   brew unlink rea && brew link rea
#
# restores the plain CLI (`brew install fmu/tap/rea` first, if Homebrew's
# autoremove removed the dependency keg together with this formula).
#
# objdump needs no setting: the Command Line Tools' /usr/bin/objdump is the
# provider REA looks for by default. GNU binutils would not do, because it is
# keg-only and prefixes its tools (`gobjdump`), so REA's `objdump` provider
# would never see it.
#
# The rest cannot be formula dependencies: Hopper, Cutter, mitmproxy and
# android-platform-tools are casks, and IDA and JEB are not packaged in Homebrew
# at all. The caveats list the cask commands and the settings for the rest.
#
# The source below is Formula/rea.rb's own tarball, used for its version,
# documentation and package manifest; `scripts/bump/rea.py` re-pins both
# formulae from one release.
class ReaFull < Formula
  desc "REA with every optional integration Homebrew can install as a formula"
  homepage "https://github.com/morluto/rea"
  url "https://registry.npmjs.org/rea-agents/-/rea-agents-7.2.0.tgz"
  sha256 "1c49ea2df2187a1dcb80add4a271cc981293d9cb99184128dce89607957d93f8"
  license "MIT"
  revision 1

  depends_on "apktool"
  depends_on "binwalk"
  # Named with the tap for the same reason rea.rb names ghidra@12.2: another
  # tap may ship a formula under one of these names, and an unqualified
  # dependency would then refuse to resolve.
  depends_on "fmu/tap/ilspycmd"
  depends_on "fmu/tap/rea"
  depends_on "gdb"
  # The launcher bakes the JDK Ghidra 12.2 requires; depend on it directly
  # rather than through rea, so its opt prefix exists before install resolves it.
  depends_on "openjdk@25"
  depends_on "rizin"
  depends_on "sigrok-cli"
  depends_on "unblob"
  depends_on "wabt"
  depends_on "wireshark"
  depends_on "yara"

  on_macos do
    on_arm do
      # REA's Wakaru lane runs on macOS arm64 through prlimit-shim and the host
      # gate Formula/rea.rb relaxes; neither is needed on an Intel Mac, which
      # has no Wakaru build to run.
      depends_on "prlimit-shim"
      depends_on "wakaru@1.14.0"
    end
  end

  on_linux do
    # Both adapters are Linux x64 only; see the notes above and the launcher
    # settings below.
    depends_on "pwntools@4.15.0" if Hardware::CPU.intel?
    depends_on "wakaru@1.14.0" if Hardware::CPU.intel?
  end

  def install
    prefix.install_metafiles
    # Keep the npm package manifest: it names the release the launcher wraps.
    prefix.install "package.json"

    # Every setting REA reads from the environment for the engines it verifies
    # and the integrations this formula depends on. The absolute keg paths keep
    # the launcher correct for an agent client that never loaded a shell
    # profile.
    settings = {
      # The engine pins `scripts/bump/rea.py` keeps in step with REA.
      "GHIDRA_INSTALL_DIR"     => formula_opt_libexec("ghidra@12.2"),
      "REA_KUNA_COMMAND"       => formula_opt_bin("kuna@1.1000")/"kuna",
      "REA_JADX_MCP_JAR"       => formula_opt_libexec("jadx-headless-mcp@0.8.0")/"jadx-headless-mcp.jar",
      # The integrations this formula depends on.
      "REA_APKTOOL_COMMAND"    => formula_opt_bin("apktool")/"apktool",
      "REA_BINWALK_COMMAND"    => formula_opt_bin("binwalk")/"binwalk",
      "REA_CAPINFOS_COMMAND"   => formula_opt_bin("wireshark")/"capinfos",
      "REA_GDB_COMMAND"        => formula_opt_bin("gdb")/"gdb",
      "REA_RIZIN_COMMAND"      => formula_opt_bin("rizin")/"rizin",
      "REA_SIGROK_COMMAND"     => formula_opt_bin("sigrok-cli")/"sigrok-cli",
      "REA_TSHARK_COMMAND"     => formula_opt_bin("wireshark")/"tshark",
      "REA_UNBLOB_COMMAND"     => formula_opt_bin("unblob")/"unblob",
      "REA_WABT_BIN_DIRECTORY" => formula_opt_bin("wabt"),
      "REA_YARA_COMMAND"       => formula_opt_bin("yara")/"yara",
      # Managed reconstruction runs ILSpy's CLI; `rea doctor` probes it.
      "REA_ILSPY_CMD_PATH"     => formula_opt_bin("ilspycmd")/"ilspycmd",
    }
    # REA's Wakaru provider runs on Linux x64 natively and on macOS arm64
    # through the patched host gate and prlimit-shim; every other host reports
    # the provider unavailable, so no setting is added there.
    if OS.mac? && Hardware::CPU.arm?
      settings["REA_WAKARU_COMMAND"] = formula_opt_bin("wakaru@1.14.0")/"wakaru"
      settings["REA_JAVASCRIPT_PRLIMIT_COMMAND"] = formula_opt_bin("prlimit-shim")/"prlimit-shim"
    elsif OS.linux? && Hardware::CPU.intel?
      settings["REA_WAKARU_COMMAND"] = formula_opt_bin("wakaru@1.14.0")/"wakaru"
      settings["REA_PWNTOOLS_PYTHON"] = formula_opt_libexec("pwntools@4.15.0")/"bin/python"
    end

    # Ghidra 12.2 requires Java 25 (application.java.min), and the JADX bridge
    # needs a full JDK: openjdk@25, which this formula depends on, is both.
    # Resolve that keg's JAVA_HOME explicitly and fail the install if it is
    # missing rather than silently omitting the launcher default.
    java_home = Language::Java.java_home("25")
    raise "openjdk@25 is required but JAVA_HOME could not be resolved" if java_home.nil?

    settings["JAVA_HOME"] = java_home

    defaults = settings.map do |name, value|
      %Q(  ["#{name}", "#{value}"],)
    end.join("\n")

    # Settings that point at a cask. A formula cannot depend on a cask, so they
    # are not part of `settings`: the launcher applies one at launch only while
    # its target is installed. REA prefers REA_ADB_PATH over PATH, so an
    # unconditional default would outlive an uninstalled cask and hide the adb a
    # user installed elsewhere.
    cask_settings = {
      "REA_ADB_PATH"         => HOMEBREW_PREFIX/"bin/adb",
      "REA_MITMDUMP_COMMAND" => HOMEBREW_PREFIX/"bin/mitmdump",
    }

    cask_defaults = cask_settings.map do |name, value|
      %Q(  ["#{name}", "#{value}"],)
    end.join("\n")

    # A Node launcher rather than a shell wrapper: `rea setup` records the path
    # REA was invoked through in the agent registrations it writes, so a shell
    # wrapper would register the inner CLI and the configured clients would
    # lose these settings. Loading the CLI in this process keeps
    # `process.argv[1]` pointing at the launcher.
    launcher = <<~JS
      #!#{formula_opt_bin("node")}/node
      // Generated by the fmu/tap rea-full formula. The caller's environment
      // wins: a setting that is already present is never overridden, except
      // for the nix-store Apple SDK redirect dropped below.
      //
      // Dynamic imports keep this file loadable whether Node classifies the
      // extensionless script as CommonJS or as ESM (the package next to it
      // declares "type": "module").
      //
      // A nix/direnv shell exports DEVELOPER_DIR and SDKROOT from nixpkgs'
      // apple-sdk, which has no Swift compiler. xcrun honours that redirect, so
      // REA's helper compile fails with "error: tool 'swiftc' not found" even
      // though the Command Line Tools provide /usr/bin/swiftc. Drop only
      // nix-store values; a deliberately selected Xcode is left alone.
      for (const name of ["DEVELOPER_DIR", "SDKROOT"]) {
        const value = process.env[name];
        if (value !== undefined && value.startsWith("/nix/store/")) {
          delete process.env[name];
        }
      }
      // Every setting REA reads from the environment for the engines it
      // verifies and the integrations this formula depends on. The absolute keg
      // paths keep the launcher correct for an agent client that never loaded a
      // shell profile.
      const defaults = [
      __REA_DEFAULTS__
      ];
      for (const [name, value] of defaults) {
        if (process.env[name] === undefined) process.env[name] = value;
      }
      // Settings whose tool comes from a cask, which a formula cannot depend
      // on. Apply one only while its target exists, so a cask removed after
      // this keg was built cannot shadow a tool the user installed elsewhere.
      const caskDefaults = [
      __REA_CASK_DEFAULTS__
      ];
      Promise.all([import("node:fs"), import("node:url")])
        .then(([fs, url]) => {
          for (const [name, value] of caskDefaults) {
            if (process.env[name] === undefined && fs.existsSync(value)) {
              process.env[name] = value;
            }
          }
          // Resolve the rea keg at launch, so `brew upgrade rea` is picked up.
          const cli = fs.realpathSync("#{formula_opt_libexec("rea")}/bin/rea");
          return import(url.pathToFileURL(cli).href);
        })
        .then(undefined, (error) => {
          console.error(error);
          process.exitCode = 1;
        });
    JS
    # The defaults are indented for the generated file; insert them after the
    # heredoc dedented so they keep that indentation.
    launcher = launcher.sub("__REA_DEFAULTS__", defaults)
    launcher = launcher.sub("__REA_CASK_DEFAULTS__", cask_defaults)

    # The npm package exposes `rea` and the legacy `rea-agents`; the launcher
    # claims both names so neither can run the unconfigured CLI.
    %w[rea rea-agents].each do |command|
      (bin/command).write launcher
      chmod 0555, bin/command
    end
  end

  def caveats
    <<~EOS
      `rea` and the package's `rea-agents` alias are installed as launchers that
      supply REA's engine and integration settings, so nothing needs to be
      exported. `rea doctor --json` reports the pinned Ghidra, Kuna and JADX
      engines, and `rea setup` registers the launcher itself, so the agent
      clients it configures inherit the same settings. An REA_* variable that
      is already exported overrides the launcher's default.

      REA's Wakaru provider runs natively on Linux x64. On macOS arm64 this
      formula also wires it: the pinned `wakaru@1.14.0` keg, the `prlimit-shim`
      limiter (Darwin has no util-linux prlimit), REA_JAVASCRIPT_PRLIMIT_COMMAND,
      and the host gate Formula/rea.rb relaxes. Elsewhere the provider reports
      itself unavailable, whatever is installed.

      On Linux x64 the bundle also pins the pwntools profile REA verifies
      (`pwntools@4.15.0` with pyelftools 0.33 and unicorn 2.1.2) and exports
      REA_PWNTOOLS_PYTHON; that adapter is Linux x64 only.

      This formula is an alternative to the plain `rea` formula, not an
      addition: both provide `bin/rea` and `bin/rea-agents`, and installing one
      after the other replaces those commands (Homebrew reports the overwritten
      links). If this formula is removed and the plain, unconfigured CLI is
      wanted back:

        brew unlink rea && brew link rea

      when Homebrew's autoremove did not also remove the `rea` dependency keg;
      `brew install fmu/tap/rea` reinstalls it otherwise.

      The remaining integrations are casks, which formulae cannot depend on:

        brew install --cask hopper-disassembler     # Hopper provider
        brew install --cask cutter                  # Cutter, rizin's GUI
        brew install --cask mitmproxy               # mitmdump
        brew install --cask android-platform-tools  # adb, Android devices

      adb and mitmdump are the cask tools the launcher configures: while the
      android-platform-tools cask installs adb into #{HOMEBREW_PREFIX}/bin and
      the mitmproxy cask links mitmdump there, REA_ADB_PATH and
      REA_MITMDUMP_COMMAND point at them, so installing either cask later
      completes that integration without reinstalling this keg. Without a cask
      its setting stays unset and REA keeps looking on PATH.

      Managed reconstruction uses ILSpy's `ilspycmd`, installed by this formula
      and named by REA_ILSPY_CMD_PATH. `rea doctor` probes it, and the agent can
      decompile a .NET assembly with it before importing the C# as inference.

      IDA and JEB are not in Homebrew. `rea doctor --json` inspects the engines
      and agent registrations only; the optional integrations are wired by the
      launcher and report themselves when a tool runs.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rea --version")
    assert_match version.to_s, shell_output("#{bin}/rea-agents --version")

    # The launcher is generated; a syntax error would otherwise only surface on
    # the next REA call.
    shell_output("#{formula_opt_bin("node")}/node --check #{bin}/rea")

    launcher = (bin/"rea").read
    %w[
      GHIDRA_INSTALL_DIR REA_KUNA_COMMAND REA_JADX_MCP_JAR
      REA_APKTOOL_COMMAND REA_BINWALK_COMMAND REA_CAPINFOS_COMMAND
      REA_GDB_COMMAND REA_RIZIN_COMMAND REA_SIGROK_COMMAND
      REA_TSHARK_COMMAND REA_UNBLOB_COMMAND REA_WABT_BIN_DIRECTORY
      REA_YARA_COMMAND REA_ILSPY_CMD_PATH REA_ADB_PATH
      REA_MITMDUMP_COMMAND JAVA_HOME
    ].each do |setting|
      assert_includes launcher, setting
    end

    # JAVA_HOME is pinned to the JDK Ghidra 12.2 requires, not whatever JDK the
    # host happens to have installed.
    assert_includes launcher, "openjdk@25"
    assert_includes launcher, %Q(  ["JAVA_HOME", "#{Language::Java.java_home("25")}"],)

    # adb comes from the android-platform-tools cask, which a formula cannot
    # depend on, so the launcher may only set it while the cask's binary is
    # there: REA prefers an absolute REA_ADB_PATH over PATH, and a stale one
    # would hide an adb installed elsewhere. `brew test` cannot install the
    # cask, so assert the guard rather than the resolved value.
    assert_includes launcher, "#{HOMEBREW_PREFIX}/bin/adb"
    assert_includes launcher, "fs.existsSync(value)"

    # A nix/direnv shell redirects xcrun to an apple-sdk that has no Swift
    # compiler, so REA's provider checks die with "error: tool 'swiftc' not
    # found". The launcher has to drop that redirect before importing the CLI;
    # `--version` above never compiles a helper, so assert the generated code.
    assert_includes launcher, '["DEVELOPER_DIR", "SDKROOT"]'

    # REA's Wakaru lane runs on Linux x64 natively and on macOS arm64 through
    # prlimit-shim and the patched host gate: assert the settings (and the
    # extra limiter) exist exactly on those hosts and nowhere else.
    if OS.mac? && Hardware::CPU.arm?
      assert_includes launcher, "REA_WAKARU_COMMAND"
      assert_includes launcher, "REA_JAVASCRIPT_PRLIMIT_COMMAND"
      refute_includes launcher, "REA_PWNTOOLS_PYTHON"
      assert_path_exists formula_opt_bin("wakaru@1.14.0")/"wakaru"
      assert_path_exists formula_opt_bin("prlimit-shim")/"prlimit-shim"
    elsif OS.linux? && Hardware::CPU.intel?
      assert_includes launcher, "REA_WAKARU_COMMAND"
      assert_includes launcher, "REA_PWNTOOLS_PYTHON"
      refute_includes launcher, "REA_JAVASCRIPT_PRLIMIT_COMMAND"
      assert_path_exists formula_opt_bin("wakaru@1.14.0")/"wakaru"
      assert_path_exists formula_opt_libexec("pwntools@4.15.0")/"bin/python"
    else
      refute_includes launcher, "REA_WAKARU_COMMAND"
      refute_includes launcher, "REA_PWNTOOLS_PYTHON"
    end

    assert_path_exists formula_opt_bin("rizin")/"rizin"
    assert_path_exists formula_opt_bin("gdb")/"gdb"
    assert_path_exists formula_opt_bin("apktool")/"apktool"
    assert_path_exists formula_opt_bin("binwalk")/"binwalk"
    assert_path_exists formula_opt_bin("wabt")/"wasm2wat"
    assert_path_exists formula_opt_bin("sigrok-cli")/"sigrok-cli"
    assert_path_exists formula_opt_bin("wireshark")/"tshark"
    assert_path_exists formula_opt_bin("wireshark")/"capinfos"
    assert_path_exists formula_opt_bin("unblob")/"unblob"
    assert_path_exists formula_opt_bin("yara")/"yara"
    assert_path_exists formula_opt_bin("ilspycmd")/"ilspycmd"
  end
end
