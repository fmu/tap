# The Rust decompiler for React Native's Hermes bytecode. React Native apps
# ship their JavaScript as `.hbc` (Hermes bytecode, HBC 40-99), which REA has no
# provider for yet: this formula is the decompiler `rea-full` installs so the
# bundle covers that target too. The release archive carries both binaries,
# `hermes-decomp` (info, disasm, decompile, tui, xref, ...) and `hermes-mcp`,
# the project's MCP server for agents that want the toolkit over stdio.
#
# Upstream publishes one self-contained archive per platform, so there is
# nothing to compile and nothing else to depend on. There is no macOS x86_64
# archive (the README lists that suffix, the release does not ship it), so an
# Intel Mac cannot install this formula; Linux is published for both
# architectures. `scripts/bump/hermes-decomp.py` re-pins the three archives
# from one release tag.
class HermesDecomp < Formula
  desc "Decompiler and toolkit for React Native Hermes bytecode"
  homepage "https://github.com/SymbioticSec/hermes-decomp"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/SymbioticSec/hermes-decomp/releases/download/v0.2.4/hermes-decomp-v0.2.4-macos-arm64.tar.gz"
      sha256 "4794eb85476c5c223a0d8553228cc9e8e1a7d0a1730d31570f63c555753f891c"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/SymbioticSec/hermes-decomp/releases/download/v0.2.4/hermes-decomp-v0.2.4-linux-x86_64.tar.gz"
      sha256 "6e070410432575698657b38d3497f66fd91c0c00f63880d6776703d81d99b5ac"
    end

    on_arm do
      url "https://github.com/SymbioticSec/hermes-decomp/releases/download/v0.2.4/hermes-decomp-v0.2.4-linux-arm64.tar.gz"
      sha256 "09d70f25ae159a815c71d6ab29e0779af94b194606a7917c8a74485698298b45"
    end
  end

  def install
    bin.install "hermes-decomp", "hermes-mcp"
  end

  def caveats
    <<~EOS
      `hermes-decomp` reads, disassembles, decompiles and patches Hermes
      bytecode (HBC 40-99); `hermes-mcp` serves the same toolkit to MCP
      clients:

        hermes-decomp decompile index.android.bundle -o out.js
        hermes-decomp tui index.android.bundle
        hermes-mcp --help

      Decompiled JavaScript is a reconstruction, not the original source, and
      the write commands patch bytecode rather than recompiling the output.

      REA has no Hermes bytecode provider yet, so there is no REA_* setting
      that points at these binaries; run them directly or register
      `hermes-mcp` with the agent client.
    EOS
  end

  test do
    assert_match "99", shell_output("#{bin}/hermes-decomp versions")
    assert_match version.to_s, shell_output("#{bin}/hermes-mcp --version")

    # The writer and the reader have to agree on a bundle: `create` emits a
    # minimal HBC v96 and `info` reads its header back.
    system bin/"hermes-decomp", "create", "-o", "minimal.hbc"
    assert_match "Version: 96", shell_output("#{bin}/hermes-decomp info #{testpath}/minimal.hbc")
  end
end
