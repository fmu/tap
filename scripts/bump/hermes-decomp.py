#!/usr/bin/env python3
"""Pin Formula/hermes-decomp.rb to the latest SymbioticSec/hermes-decomp release.

Upstream publishes one archive per platform from every tag, each containing
both `hermes-decomp` and `hermes-mcp`, so the formula follows one release and
all its checksums are the SHA-256 of that tag's archives. The release has no
macOS x86_64 archive, so the formula pins the macOS arm64 and both Linux
archives; a platform that upstream starts (or stops) publishing needs a manual
formula change, not a silent re-pin.

Homebrew recovers the version from the archive URL, so anything but a
v<major>.<minor>... tag is refused rather than pinned under a version Homebrew
would have to guess.
"""

import os
import re

from _common import (
    asset_sha256,
    fail,
    latest_tag,
    pinned_version,
    read,
    replace_sha_after_url,
    report,
    version_from_tag,
    write,
)

REPO = "SymbioticSec/hermes-decomp"
FORMULA = "Formula/hermes-decomp.rb"
PLATFORMS = ("macos-arm64", "linux-x86_64", "linux-arm64")

_PIN = r'hermes-decomp-v([^/"]+)-macos-arm64\.tar\.gz'
_TAG = re.compile(r"v\d+(?:\.\d+)+")


def main() -> None:
    tag = os.environ.get("RELEASE_TAG", "").strip() or latest_tag(REPO)
    if not _TAG.fullmatch(tag):
        fail(f"{REPO} release tag {tag!r} is not v<major>.<minor>...; refusing to pin it")
    version = version_from_tag(tag)

    text = read(FORMULA)
    pinned = pinned_version(text, _PIN, FORMULA)
    if pinned == version:
        report("hermes-decomp", pinned, version)
        return

    assets = {
        platform: f"hermes-decomp-v{version}-{platform}.tar.gz"
        for platform in PLATFORMS
    }
    shas = {platform: asset_sha256(REPO, tag, asset) for platform, asset in assets.items()}

    for platform, asset in assets.items():
        text, count = re.subn(
            r"https://github\.com/"
            + re.escape(REPO)
            + r"/releases/download/v[^\"/]+/hermes-decomp-v[^\"/]+-"
            + re.escape(platform)
            + r"\.tar\.gz",
            f"https://github.com/{REPO}/releases/download/{tag}/{asset}",
            text,
        )
        if count != 1:
            fail(f"{FORMULA}: expected one {platform} URL, found {count}")
        text = replace_sha_after_url(text, asset, shas[platform], FORMULA)

    write(FORMULA, text)
    report("hermes-decomp", pinned, version)


if __name__ == "__main__":
    main()
