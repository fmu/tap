# ilspycmd is the command-line half of ILSpy, the decompiler REA points at for
# managed reconstruction: `REA_ILSPY_CMD_PATH` names it, `rea doctor` probes
# `ilspycmd --version`, and the agent runs it against a .NET assembly before
# importing the decompiled C# as inference.
#
# The `ilspycmd` NuGet package is only a dotnet-tool shim; the executable
# payload is `ilspycmd.any`, a framework-dependent .NET 10 tool with every
# dependency DLL bundled. This formula installs that payload and a launcher
# around `dotnet@10`, so nothing is restored from NuGet at install time and the
# tool runs on the runtime its runtimeconfig targets.
#
# `scripts/bump/ilspycmd.py` follows the stable releases on NuGet's flat
# container and refuses to move when the payload targets a different .NET major,
# because that changes the dotnet keg this formula needs.
class Ilspycmd < Formula
  desc "Command-line decompiler for .NET assemblies"
  homepage "https://github.com/icsharpcode/ILSpy"
  url "https://api.nuget.org/v3-flatcontainer/ilspycmd.any/11.3.0.10298/ilspycmd.any.11.3.0.10298.nupkg"
  sha256 "5c4ca58e1ce27bcf7fc1b3b73afdf97e40a7132647e59f5d8577c4d0605663c4"
  license "MIT"

  depends_on "dotnet@10"

  def install
    # A .nupkg is a ZIP that Homebrew stages as an opaque file, so expand it
    # here; the payload is the framework-dependent tool with its dependencies.
    nupkgs = Pathname.glob("*.nupkg")
    odie "ilspycmd: expected one staged .nupkg, found #{nupkgs.length}" if nupkgs.length != 1
    system "unzip", "-q", nupkgs.first, "-d", "pkg"

    payload = Pathname.pwd/"pkg/tools/net10.0/any"
    odie "ilspycmd: payload not found; the NuGet layout changed" unless payload.directory?

    libexec.install payload.children

    (bin/"ilspycmd").write <<~SH
      #!/bin/bash
      exec "#{formula_opt_bin("dotnet@10")}/dotnet" "#{libexec}/ilspycmd.dll" "$@"
    SH
    chmod 0555, bin/"ilspycmd"
  end

  test do
    assert_match "ilspycmd:", shell_output("#{bin}/ilspycmd --version")
  end
end
