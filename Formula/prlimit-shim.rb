# prlimit-shim gives hosts without util-linux a prlimit(1)-compatible limiter.
#
# REA launches its external parsers through prlimit with soft and hard ceilings
# (--as/--fsize/--cpu/--core, then "--", then the engine). One of those lanes,
# Wakaru, is otherwise usable on macOS arm64 once a limiter exists, so
# Formula/rea.rb relaxes that lane's Linux-only host gate and Formula/rea-full.rb
# points REA_JAVASCRIPT_PRLIMIT_COMMAND here on macOS arm64.
#
# The script is maintained in this tap rather than upstream: it is a small,
# auditable adapter, not a reimplementation of prlimit. Its source is this
# repository's `tools/prlimit-shim`, served from `main`, so the sha256 below is
# the checksum of that exact file; editing the script without updating this
# formula makes `brew install` fail loudly instead of installing unreviewed
# bytes. Bump `version` with the script when its behaviour changes.
#
# RLIMIT_AS is not enforceable on Darwin; the shim accepts --as, reports that
# on stderr, and enforces the file-size and CPU ceilings that bound a parser's
# output and runtime.
class PrlimitShim < Formula
  desc "Apply util-linux prlimit resource limits on hosts without prlimit"
  homepage "https://github.com/fmu/tap"
  url "https://raw.githubusercontent.com/fmu/tap/main/tools/prlimit-shim"
  version "0.1.0"
  sha256 "f241cb3d11462ff2a2aef3a526bea6d612688ef78701e59836003dd37c946b7b"
  license "MIT"

  depends_on :macos

  def install
    bin.install "prlimit-shim"
  end

  test do
    # The limits REA passes must be visible to the child, and the child's exit
    # status and signals must be its own.
    assert_match "prlimit-shim #{version}", shell_output("#{bin}/prlimit-shim --version")
    assert_equal "65536",
                 shell_output("#{bin}/prlimit-shim --fsize=67108864:67108864 -- /bin/sh -c 'ulimit -f'").strip
    assert_equal "30",
                 shell_output("#{bin}/prlimit-shim --cpu=30:30 -- /bin/sh -c 'ulimit -t'").strip
    # The child's exit status is the shim's, not a wrapper's.
    shell_output("#{bin}/prlimit-shim -- /bin/sh -c 'exit 7'", 7)
    assert_match "warning: RLIMIT_AS", shell_output("#{bin}/prlimit-shim --as=1048576:1048576 -- /usr/bin/true 2>&1")
  end
end
