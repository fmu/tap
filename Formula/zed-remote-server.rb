# zed-remote-server is the headless half of Zed's remote development: the
# editor runs it on the remote host (over SSH or in a dev container) to serve
# file access, terminals, tasks, language servers and the debugger, while the
# UI keeps running locally.
#
# Upstream attaches one prebuilt binary per platform to every Zed release, so
# this formula installs that asset instead of building Zed's workspace. The
# asset is a bare gzip stream rather than a tarball, and what it unpacks to is
# its stored member name (`remote-server` on macOS, `remote_server` on Linux)
# rather than the asset name, so `install` takes the single file it produced.
#
# Zed normally provisions the server itself: it looks for a matching
# `~/.zed_server/zed-remote-server-<version>` on the host and downloads or
# uploads one when it is missing. This formula is for hosts where that is not
# wanted or not possible, and for pinning a known server version ahead of time.
#
# Upstream ships Linux and macOS builds only; the tap is POSIX-only, so there is
# no formula for the Windows assets. `scripts/bump/zed-remote-server.py` re-pins
# all four POSIX assets together, so the keg never mixes versions.
class ZedRemoteServer < Formula
  desc "Remote development server for the Zed editor"
  homepage "https://github.com/zed-industries/zed"
  license any_of: ["GPL-3.0-or-later", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/zed-industries/zed/releases/download/v1.32.0/zed-remote-server-macos-aarch64.gz"
      sha256 "075be3cf5ad1887b127a2124879a3031c1ab8131da58122bb97674002e1621ae"
    end

    on_intel do
      url "https://github.com/zed-industries/zed/releases/download/v1.32.0/zed-remote-server-macos-x86_64.gz"
      sha256 "0ae1c1b6b75bac43b6ac5f66995723599950e9d1282552dd4bb90baa6f0e81e4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zed-industries/zed/releases/download/v1.32.0/zed-remote-server-linux-aarch64.gz"
      sha256 "2e4496d7b77be53fd2cfdeb517ea5ca84836216b2ac83b90f51701f9662fbe1c"
    end

    on_intel do
      url "https://github.com/zed-industries/zed/releases/download/v1.32.0/zed-remote-server-linux-x86_64.gz"
      sha256 "855f7e7b3eee5859b4b814e9272791a2919c4b8a52f885445f5062c5d3824d78"
    end
  end

  def install
    binary = Dir["*"].find { |path| File.file?(path) }
    odie "no binary in the unpacked zed-remote-server asset" if binary.nil?

    bin.install binary => "zed-remote-server"
  end

  def caveats
    <<~EOS
      This is the server binary Zed runs on a remote host, not the editor.
      Zed keeps its own copy per host and version under ~/.zed_server and
      installs one when the version you connect with has no matching binary
      there; this keg is the same upstream release asset, for provisioning a
      host ahead of time or for pinning a known server version.

      Zed finds a server binary under ~/.zed_server, so a Homebrew install
      does not replace the copy the editor manages. To inspect the release
      independently of Zed:

        zed-remote-server version

      The `run` and `proxy` subcommands are the protocol between the editor
      and the host, and the editor starts them with sockets and file paths of
      its own choosing.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/zed-remote-server version").strip
    assert_match "Usage: zed-remote-server", shell_output("#{bin}/zed-remote-server --help")
  end
end
